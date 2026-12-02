import BuildUI

/// Ticks once a second while someone listens. A dependency, so tests tick when they choose.
public nonisolated struct Ticker: DependencyKey {
    /// A new stream of ticks for each listener, ending when the listener stops.
    public var ticks: @Sendable () -> AsyncStream<Void>

    public init(ticks: @escaping @Sendable () -> AsyncStream<Void>) {
        self.ticks = ticks
    }

    public static let liveValue = Ticker(ticks: {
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
    public static let testValue = Ticker(ticks: { AsyncStream { _ in } })
    public static let previewValue = liveValue
}
