import BuildUI
import SwiftUI

@main
struct QuizApp: App {
    var body: some Scene {
        WindowGroup {
            AppView()
        }
    }
}

/// The one place that knows every screen: it builds them and turns their navigation into routes.
struct AppView: View {
    @State private var router = Router<AppRoute>()

    var body: some View {
        RouterStack(router) {
            QuizListView(provider: ViewStateProvider(of: QuizList()) { navigationAction in
                switch navigationAction {
                case .quiz(let id): router.push(.quiz(id: id))
                }
            })
        } destination: { route, router in
            switch route {
            case .quiz(let id):
                PlayQuizView(provider: ViewStateProvider(of: PlayQuiz(), initialState: .init(quizID: id)) { navigationAction in
                    switch navigationAction {
                    case .results(let score, let total): router.push(.results(score: score, total: total))
                    case .previousScreen: router.back()
                    }
                })
            case .results(let score, let total):
                Text("\(score) of \(total)")   // the results screen comes next
            }
        }
    }
}
