import BuildUI

/// Ticks once a second while someone listens. A dependency, so tests tick when they choose.
nonisolated struct Ticker: DependencyKey {
    var ticks: @Sendable () -> AsyncStream<Void>

    static let liveValue = Ticker(ticks: {
        AsyncStream { continuation in
            let task = Task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(1))
                    continuation.yield()
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    })

    /// Never ticks; tests that need ticks replace it.
    static let testValue = Ticker(ticks: { AsyncStream { _ in } })
    static let previewValue = liveValue
}
