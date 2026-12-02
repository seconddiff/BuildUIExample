import BuildUI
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

    @Test func aNewSyncKeepsTheBannerUp() async {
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
        syncStore.events.send(.started)   // another sync, before the banner hid
        await banner.receive(.syncEventReceived(.started)) { $0.status = .syncing }

        tick.yield()   // the hide timer was cancelled: nothing arrives
        banner.close()
        await banner.finish()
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
