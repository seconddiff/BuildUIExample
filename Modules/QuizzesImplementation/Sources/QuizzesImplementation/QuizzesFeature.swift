import BuildUI
import Quizzes
import SwiftUI

/// The quizzes feature's entry point. Opening a quiz or creating one leaves the feature: the app
/// decides where those go.
public struct QuizzesFeature: Feature {
    public init() {}

    /// The screen for `route`. Playing and creating quizzes are exits: the app decides where they
    /// lead.
    public func view(
        for route: QuizzesRoute,
        router: FeatureRouter<QuizzesRoute, QuizzesExit>
    ) -> some View {
        switch route {
        case .list:
            QuizListView(model: ViewModel(of: QuizList()) { navigationAction in
                switch navigationAction {
                case .quiz(let id): router.exit(.quiz(id: id))
                case .createQuiz: router.exit(.createQuiz)
                }
            })
        }
    }
}

#Preview {
    FeatureStack(QuizzesFeature(), root: .list) { exit in
        print("Quizzes wants to leave:", exit)
    }
}
