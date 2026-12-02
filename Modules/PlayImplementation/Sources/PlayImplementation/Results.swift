import BuildUI
import QuizKit
import SwiftUI

/// Shows how a quiz went, and offers another go.
struct Results: Updater {
    struct State: Equatable {
        let quizID: Quiz.ID
        let score: Int
        let total: Int

        var message: String {
            if score == 0 { return "Better luck next time." }
            return score == total ? "Perfect!" : "Well done."
        }
    }

    enum Action: Equatable {
        case playAgainTapped
        case doneTapped
    }

    enum NavigationAction: Equatable {
        case quiz(id: Quiz.ID)
        case previousScreen
    }

    func update(_ state: inout State, with action: Action) -> Command<Self> {
        switch action {
        case .playAgainTapped:
            return .navigate(to: .quiz(id: state.quizID))
        case .doneTapped:
            return .navigate(to: .previousScreen)
        }
    }
}

struct ResultsView: View {
    @State var model: ViewModelOf<Results>

    var body: some View {
        VStack(spacing: 16) {
            Text("\(model.score) of \(model.total)")
                .font(.system(size: 64, weight: .bold).monospacedDigit())
            Text(model.message)
                .font(.title3)
            Button("Play again") { model.trigger(.playAgainTapped) }
                .buttonStyle(.borderedProminent)
            Button("Done") { model.trigger(.doneTapped) }
        }
        .navigationTitle("Results")
    }
}

#Preview {
    NavigationStack {
        ResultsView(model: ViewModel(
            of: Results(),
            initialState: .init(quizID: 1, score: 2, total: 2)
        ))
    }
}
