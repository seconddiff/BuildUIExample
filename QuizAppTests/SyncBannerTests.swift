import BuildUI
import os
import BuildUITesting
import Testing
@testable import QuizApp

@MainActor
struct SyncBannerTests {
    @Test func showsASuccessfulSyncThenHides() async {
        let syncStore = SyncStore(api: .instant)
        let (ticks, tick) = AsyncStream<Void>.makeStream()
        let banner = TestViewStateProvider(of: SyncBanner()) {
            $0[SyncStore.self] = syncStore
            $0[Ticker.self] = Ticker(ticks: { ticks })
        }

        await banner.trigger(.appeared)
        await syncStore.sync([])
        await banner.receive(.syncEventReceived(.started)) { $0.status = .syncing }
        await banner.receive(.syncEventReceived(.finished)) { $0.status = .synced }

        tick.yield()
        await banner.receive(.hideTimerFired) { $0.status = .hidden }

        banner.close()
        await banner.finish()
    }

    @Test func showsAFailedSync() async {
        let syncStore = SyncStore(api: SyncAPI(upload: { _ in throw SyncAPI.Offline() }))
        let banner = TestViewStateProvider(of: SyncBanner()) {
            $0[SyncStore.self] = syncStore
            $0[Ticker.self] = .testValue   // never ticks: stays visible
        }

        await banner.trigger(.appeared)
        await syncStore.sync([])
        await banner.receive(.syncEventReceived(.started)) { $0.status = .syncing }
        await banner.receive(.syncEventReceived(.failed(reason: "You seem to be offline."))) {
            $0.status = .failed("You seem to be offline.")
        }

        banner.close()
        await banner.finish()
    }

    @Test func aNewSyncKeepsTheBannerUp() async throws {
        let syncStore = SyncStore(api: .instant)
        let ticker = ManualTicker()
        let banner = TestViewStateProvider(of: SyncBanner()) {
            $0[SyncStore.self] = syncStore
            $0[Ticker.self] = ticker.ticker
        }

        await banner.trigger(.appeared)
        await syncStore.sync([])
        await banner.receive(.syncEventReceived(.started)) { $0.status = .syncing }
        await banner.receive(.syncEventReceived(.finished)) { $0.status = .synced }
        try await Task.sleep(for: .milliseconds(50))   // the hide timer is waiting for a tick

        syncStore.events.send(.started)   // another sync, before the banner hid
        await banner.receive(.syncEventReceived(.started)) { $0.status = .syncing }

        ticker.tick()
        try await Task.sleep(for: .milliseconds(50))   // a hide would arrive now, and fail finish()
        banner.close()
        await banner.finish()
    }

    @Test func aReplacedSyncIsNotAFailure() async {
        let syncStore = SyncStore(api: SyncAPI(upload: { _ in try await Task.sleep(for: .seconds(10)) }))
        var events = syncStore.events.values().makeAsyncIterator()

        let first = Task { await syncStore.sync([]) }
        #expect(await events.next() == .started)
        first.cancel()   // what a second tap on Sync does
        await first.value

        syncStore.events.send(.finished)   // the next event the banner sees
        #expect(await events.next() == .finished)
    }

    @Test func theListStartsASync() async {
        let syncStore = SyncStore(api: .instant)
        var events = syncStore.events.values().makeAsyncIterator()
        let list = TestViewStateProvider(of: QuizList()) {
            $0[QuizStore.self] = QuizStore(api: .instant)
            $0[SyncStore.self] = syncStore
        }

        await list.trigger(.syncTapped)
        await list.finish()

        #expect(await events.next() == .started)
        #expect(await events.next() == .finished)
    }
}

/// A ticker the test ticks. Every listener gets its own stream, as with the live ticker.
nonisolated final class ManualTicker: Sendable {
    private let listeners = OSAllocatedUnfairLock(initialState: [AsyncStream<Void>.Continuation]())

    var ticker: Ticker {
        Ticker(ticks: { [listeners] in
            let (stream, continuation) = AsyncStream<Void>.makeStream()
            listeners.withLock { $0.append(continuation) }
            return stream
        })
    }

    func tick() {
        listeners.withLock { $0.forEach { $0.yield() } }
    }
}
