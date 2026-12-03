import BuildUI
import Play
import QuizKit
import SwiftUI

/// The play feature's entry point: a quiz, then its results.
public struct PlayFeature: Feature {
    public init() {}

    /// The screen for `route`: playing a quiz, or its results.
    public func view(for route: PlayRoute, router: FeatureRouter<PlayRoute, Never>) -> some View {
        switch route {
        case .quiz(let id):
            PlayQuizView(model: ViewModel(of: PlayQuiz(), initialState: .init(quizID: id)) { navigationAction in
                switch navigationAction {
                case .results(let quizID, let score, let total):
                    // In place of the finished quiz, so back leaves the feature.
                    router.pop()
                    router.push(.results(quizID: quizID, score: score, total: total))
                case .previousScreen:
                    router.back()
                }
            })
        case .results(let quizID, let score, let total):
            ResultsView(model: ViewModel(
                of: Results(),
                initialState: .init(quizID: quizID, score: score, total: total)
            ) { navigationAction in
                switch navigationAction {
                case .quiz(let id):
                    // A fresh attempt, in place of the results.
                    router.pop()
                    router.push(.quiz(id: id))
                case .previousScreen:
                    router.back()
                }
            })
        }
    }
}

#Preview {
    FeatureStack(PlayFeature(), root: .quiz(id: 1)) { _ in
    } withDependencies: {
        $0[QuizStore.self] = .previewWithSamples
    }
}
