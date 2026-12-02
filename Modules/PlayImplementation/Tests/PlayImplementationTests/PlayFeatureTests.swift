import BuildUI
import Play
import PlayImplementation
import Testing

private enum HostRoute: Hashable {
    case play(PlayRoute)
}

@MainActor
struct PlayFeatureTests {
    @Test func everyRouteHasAScreen() {
        let router = Router<HostRoute>().scope(HostRoute.play)
        _ = PlayFeature().view(for: .quiz(id: 1), router: router)
        _ = PlayFeature().view(for: .results(quizID: 1, score: 1, total: 2), router: router)
    }
}
