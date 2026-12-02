import BuildUI
import Quizzes
import QuizzesImplementation
import Testing

/// The routes a host wraps the feature's in, as the app does.
private enum HostRoute: Hashable {
    case quizzes(QuizzesRoute)
}

@MainActor
struct QuizzesFeatureTests {
    @Test func everyRouteHasAScreen() {
        let router = Router<HostRoute>().scope(HostRoute.quizzes) { (_: QuizzesExit) in }
        _ = QuizzesFeature().view(for: .list, router: router)
    }
}
