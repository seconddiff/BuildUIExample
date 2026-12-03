import BuildUI
import QuizKit
import SwiftUI

/// Step 2 of creating a quiz: its questions, then saving it.
struct QuizQuestions: Updater {
    struct State: DefaultStateEquatable {
        var title = ""
        var questions: [Question] = []
        var questionText = ""
        var answers = ["", "", ""]
        var correctAnswer = 0
        var isSaving = false
        var errorMessage: String?

        var canAddQuestion: Bool {
            ([questionText] + answers).allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        }
        var canSave: Bool { !questions.isEmpty && !isSaving }
    }

    enum Action: Equatable {
        case appeared
        case draftChanged(QuizDraft)
        case questionTextChanged(String)
        case answerChanged(index: Int, text: String)
        case correctAnswerChanged(Int)
        case addQuestionTapped
        case saveTapped
        case saved
        case saveFailed(String)
    }

    enum NavigationAction: Equatable {
        case quizList
    }

    @Dependency(QuizDraftStore.self) var draftStore
    @Dependency(QuizStore.self) var quizStore

    func update(_ state: inout State, with action: Action) -> Command<Self> {
        switch action {
        case .appeared:
            return .listen(to: draftStore.draft.values(), onEach: Action.draftChanged)
                .cancellable(id: "draft", cancelInFlight: true)

        case .draftChanged(let draft):
            state.title = draft.title
            state.questions = draft.questions
            return .none

        case .questionTextChanged(let text):
            state.questionText = text
            return .none

        case .answerChanged(let index, let text):
            state.answers[index] = text
            return .none

        case .correctAnswerChanged(let index):
            state.correctAnswer = index
            return .none

        case .addQuestionTapped:
            guard state.canAddQuestion else { return .none }
            let question = Question(
                text: state.questionText,
                answers: state.answers,
                correctAnswer: state.correctAnswer
            )
            draftStore.draft.update { $0.questions.append(question) }   // shown through draftChanged
            state.questionText = ""
            state.answers = ["", "", ""]
            state.correctAnswer = 0
            return .none

        case .saveTapped:
            guard state.canSave else { return .none }   // a second tap while saving does nothing
            state.isSaving = true
            state.errorMessage = nil
            let draft = draftStore.draft.value
            let title = draft.title.trimmingCharacters(in: .whitespaces)
            return .run { [quizStore] trigger in
                do {
                    _ = try await quizStore.add(title: title, questions: draft.questions)
                    await trigger(.saved)
                } catch {
                    await trigger(.saveFailed("Could not save the quiz."))
                }
            }
            .keepsRunningAfterClose()   // closing the sheet mid-save still saves it

        case .saved:
            state.isSaving = false
            return .navigate(to: .quizList)

        case .saveFailed(let message):
            state.isSaving = false
            state.errorMessage = message
            return .none
        }
    }
}

struct QuizQuestionsView: View {
    @State var model: ViewModelOf<QuizQuestions>

    var body: some View {
        Form {
            Section("Questions") {
                ForEach(model.questions.indices, id: \.self) { index in
                    Text(model.questions[index].text)
                }
            }
            Section("New question") {
                TextField(
                    "Question",
                    text: model.binding(\.questionText, onChange: QuizQuestions.Action.questionTextChanged)
                )
                ForEach(0..<3, id: \.self) { index in
                    TextField("Answer \(index + 1)", text: model.binding(\.answers[index]) {
                        .answerChanged(index: index, text: $0)
                    })
                }
                Picker(
                    "Correct answer",
                    selection: model.binding(\.correctAnswer, onChange: QuizQuestions.Action.correctAnswerChanged)
                ) {
                    ForEach(0..<3, id: \.self) { Text("Answer \($0 + 1)").tag($0) }
                }
                Button("Add question") { model.trigger(.addQuestionTapped) }
                    .disabled(!model.canAddQuestion)
            }
            if let errorMessage = model.errorMessage {
                Text(errorMessage).foregroundStyle(.red)
            }
        }
        .navigationTitle(model.title)
        .navigationBarBackButtonHidden(model.isSaving)   // no leaving mid-save: a failed save
        .interactiveDismissDisabled(model.isSaving)      // would have no screen to show it on
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                if model.isSaving {
                    ProgressView()
                } else {
                    Button("Save") { model.trigger(.saveTapped) }
                        .disabled(!model.canSave)
                }
            }
        }
        .onLoad { model.trigger(.appeared) }
    }
}

#Preview {
    NavigationStack {
        QuizQuestionsView(model: ViewModel(of: QuizQuestions()))
    }
}
