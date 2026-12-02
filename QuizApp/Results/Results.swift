import BuildUI
import SwiftUI

/// Shows how a quiz went, and offers another go.
struct Results: Updater {
    struct State: Equatable {
        let quizID: Quiz.ID
        let score: Int
        let total: Int

        var message: String {
            switch score {
            case total where total > 0: "Perfect!"
            case 0: "Better luck next time."
            default: "Well done."
            }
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
    @State var provider: ViewStateProviderOf<Results>

    var body: some View {
        VStack(spacing: 16) {
            Text("\(provider.score) of \(provider.total)")
                .font(.system(size: 64, weight: .bold).monospacedDigit())
            Text(provider.message)
                .font(.title3)
            Button("Play again") { provider.trigger(.playAgainTapped) }
                .buttonStyle(.borderedProminent)
            Button("Done") { provider.trigger(.doneTapped) }
        }
        .navigationTitle("Results")
    }
}

#Preview {
    NavigationStack {
        ResultsView(provider: ViewStateProvider(
            of: Results(),
            initialState: .init(quizID: 1, score: 2, total: 2)
        ))
    }
}
