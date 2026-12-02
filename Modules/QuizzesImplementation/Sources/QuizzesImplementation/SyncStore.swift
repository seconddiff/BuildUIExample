import BuildUI
import QuizKit

/// Something that happened while syncing. Events, not a value: a banner that starts listening
/// later should not be told about a sync that ended long ago.
nonisolated enum SyncEvent: Equatable, Sendable {
    case started
    case finished
    case failed(reason: String)
}

/// Uploads quizzes. A real app would call a server; this one waits, and sometimes fails.
nonisolated struct SyncAPI: Sendable {
    var upload: @Sendable ([Quiz]) async throws -> Void

    struct Offline: Error {}

    static let live = SyncAPI(upload: { _ in
        try await Task.sleep(for: .seconds(1.5))
        if Int.random(in: 0..<3) == 0 { throw Offline() }
    })
    static let instant = SyncAPI(upload: { _ in })

    /// Takes a moment and always succeeds.
    static let preview = SyncAPI(upload: { _ in try await Task.sleep(for: .seconds(1.5)) })
}

/// Syncs quizzes in the background, and tells everyone listening what happened.
final class SyncStore: DependencyKey {
    let events = Broadcast<SyncEvent>()
    private let api: SyncAPI

    init(api: SyncAPI) {
        self.api = api
    }

    func sync(_ quizzes: [Quiz]) async {
        events.send(.started)
        do {
            try await api.upload(quizzes)
            events.send(.finished)
        } catch is CancellationError {
            return   // a newer sync replaced this one: it did not fail
        } catch {
            events.send(.failed(reason: "You seem to be offline."))
        }
    }

    static let liveValue = SyncStore(api: .live)
    static let testValue = SyncStore(api: .instant)
    static let previewValue = SyncStore(api: .preview)
}
