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
                Text("Quiz \(id)")   // the play screen comes next
            }
        }
    }
}
