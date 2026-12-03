import BuildUI
import QuizKit
import SwiftUI

/// Step 1 of creating a quiz: its title.
struct QuizDetails: Updater {
    struct State: DefaultStateEquatable {
        var title = ""

        var canContinue: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    enum Action: Equatable {
        case titleChanged(String)
        case nextTapped
        case cancelTapped
    }

    enum NavigationAction: Equatable {
        case questions
        case previousScreen
    }

    @Dependency(QuizDraftStore.self) var draftStore

    func update(_ state: inout State, with action: Action) -> Command<Self> {
        switch action {
        case .titleChanged(let title):
            state.title = title
            draftStore.draft.update { $0.title = title }
            return .none
        case .nextTapped:
            guard state.canContinue else { return .none }
            return .navigate(to: .questions)
        case .cancelTapped:
            return .navigate(to: .previousScreen)
        }
    }
}

struct QuizDetailsView: View {
    @State var model: ViewModelOf<QuizDetails>

    var body: some View {
        Form {
            TextField("Title", text: model.binding(\.title, onChange: QuizDetails.Action.titleChanged))
        }
        .navigationTitle("New Quiz")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { model.trigger(.cancelTapped) }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Next") { model.trigger(.nextTapped) }
                    .disabled(!model.canContinue)
            }
        }
    }
}

#Preview {
    NavigationStack {
        QuizDetailsView(model: ViewModel(of: QuizDetails()))
    }
}
