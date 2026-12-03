import BuildUI
import CreateQuiz
import SwiftUI

/// The create-quiz feature's entry point: a title, then questions, then saving.
public struct CreateQuizFeature: Feature {
    public init() {}

    /// Present `.details` with these, so the flow's screens share one fresh draft, gone when the
    /// sheet closes: `router.present(.createQuiz(.details), withDependencies: CreateQuizFeature.newDraft)`.
    public static func newDraft(_ dependencies: inout DependencyValues) {
        dependencies[QuizDraftStore.self] = QuizDraftStore()
    }

    /// The screen for `route`: one step of creating a quiz. Present the first step with
    /// `newDraft(_:)`, so the steps share a fresh draft.
    public func view(
        for route: CreateQuizRoute,
        router: FeatureRouter<CreateQuizRoute, Never>
    ) -> some View {
        switch route {
        case .details:
            QuizDetailsView(model: ViewModel(of: QuizDetails()) { navigationAction in
                switch navigationAction {
                case .questions: router.push(.questions)
                case .previousScreen: router.back()   // the sheet's first screen: closes it
                }
            })
        case .questions:
            QuizQuestionsView(model: ViewModel(of: QuizQuestions()) { navigationAction in
                switch navigationAction {
                case .quizList: router.dismiss()
                }
            })
        }
    }
}

#Preview {
    FeatureStack(CreateQuizFeature(), root: .details, withDependencies: CreateQuizFeature.newDraft)
}
