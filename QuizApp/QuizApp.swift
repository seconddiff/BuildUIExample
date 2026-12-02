import BuildUI
import CreateQuizImplementation
import PlayImplementation
import QuizKitImplementation   // linked for QuizStore's live value
import QuizzesImplementation
import SwiftUI

@main
struct QuizApp: App {
    var body: some Scene {
        WindowGroup {
            AppView()
        }
    }
}

/// The one place that knows every feature. It knows none of their screens: it shows each feature's
/// routes with the feature's entry point, and decides where the features' exits lead.
struct AppView: View {
    @State private var router = Router<AppRoute>()

    var body: some View {
        RouterStack(router) {
            screen(for: .quizzes(.list), router: router)
        } destination: { route, router in
            screen(for: route, router: router)
        }
    }

    @ViewBuilder
    private func screen(for route: AppRoute, router: Router<AppRoute>) -> some View {
        switch route {
        case .quizzes(let route):
            QuizzesFeature().view(for: route, router: router.scope(AppRoute.quizzes) { exit in
                switch exit {
                case .quiz(let id):
                    router.push(.play(.quiz(id: id)))
                case .createQuiz:
                    router.present(.createQuiz(.details), withDependencies: CreateQuizFeature.newDraft)
                }
            })
        case .play(let route):
            PlayFeature().view(for: route, router: router.scope(AppRoute.play))
        case .createQuiz(let route):
            CreateQuizFeature().view(for: route, router: router.scope(AppRoute.createQuiz))
        }
    }
}
