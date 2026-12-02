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
                case .quiz(let id):
                    router.push(.quiz(id: id))
                case .createQuiz:
                    // A fresh draft, shared by the sheet's screens and gone when it closes.
                    router.present(.createQuiz, withDependencies: { $0[QuizDraftStore.self] = QuizDraftStore() })
                }
            })
        } destination: { route, router in
            switch route {
            case .quiz(let id):
                PlayQuizView(provider: ViewStateProvider(of: PlayQuiz(), initialState: .init(quizID: id)) { navigationAction in
                    switch navigationAction {
                    case .results(let quizID, let score, let total):
                        // In place of the finished quiz, so back goes to the list.
                        router.pop()
                        router.push(.results(quizID: quizID, score: score, total: total))
                    case .previousScreen:
                        router.back()
                    }
                })
            case .results(let quizID, let score, let total):
                ResultsView(provider: ViewStateProvider(
                    of: Results(),
                    initialState: .init(quizID: quizID, score: score, total: total)
                ) { navigationAction in
                    switch navigationAction {
                    case .quiz(let id): router.path = [.quiz(id: id)]   // a fresh attempt
                    case .previousScreen: router.back()
                    }
                })
            case .createQuiz:
                QuizDetailsView(provider: ViewStateProvider(of: QuizDetails()) { navigationAction in
                    switch navigationAction {
                    case .questions: router.push(.createQuestions)
                    case .previousScreen: router.back()   // the sheet's first screen: closes it
                    }
                })
            case .createQuestions:
                QuizQuestionsView(provider: ViewStateProvider(of: QuizQuestions()) { navigationAction in
                    switch navigationAction {
                    case .quizList: router.dismiss()
                    }
                })
            }
        }
    }
}
