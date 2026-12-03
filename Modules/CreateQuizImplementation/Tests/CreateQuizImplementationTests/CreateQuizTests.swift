import BuildUI
import BuildUITesting
import QuizKit
import Testing
@testable import CreateQuizImplementation

@MainActor
struct CreateQuizTests {
    private let capital = Question(text: "Capital of Italy?", answers: ["Rome", "Milan", "Turin"], correctAnswer: 0)

    @Test func detailsWritesTheTitleToTheDraft() async {
        let draftStore = QuizDraftStore()
        let details = TestViewModel(of: QuizDetails()) { $0[QuizDraftStore.self] = draftStore }

        await details.trigger(.titleChanged("Europe")) { $0.title = "Europe" }
        #expect(draftStore.draft.value.title == "Europe")

        await details.trigger(.nextTapped)
        details.receiveNavigation(to: .questions)
        await details.finish()
    }

    @Test func questionsAddsToTheDraftAndShowsIt() async {
        let draftStore = QuizDraftStore()
        let questions = TestViewModel(of: QuizQuestions()) {
            $0[QuizDraftStore.self] = draftStore
            $0[QuizStore.self] = QuizStore(api: .instant)
        }

        await questions.trigger(.appeared)
        await questions.receive(.draftChanged(QuizDraft()))
        await questions.trigger(.questionTextChanged("Capital of Italy?")) { $0.questionText = "Capital of Italy?" }
        await questions.trigger(.answerChanged(index: 0, text: "Rome")) { $0.answers[0] = "Rome" }
        await questions.trigger(.answerChanged(index: 1, text: "Milan")) { $0.answers[1] = "Milan" }
        await questions.trigger(.answerChanged(index: 2, text: "Turin")) { $0.answers[2] = "Turin" }
        await questions.trigger(.addQuestionTapped) {   // the form resets…
            $0.questionText = ""
            $0.answers = ["", "", ""]
        }
        await questions.receive(.draftChanged(QuizDraft(questions: [capital]))) {   // …and the draft shows it
            $0.questions = [capital]
        }

        questions.close()
        await questions.finish()
    }

    @Test func bothScreensShareOneDraft() async {
        let draftStore = QuizDraftStore()
        let details = TestViewModel(of: QuizDetails()) { $0[QuizDraftStore.self] = draftStore }
        let questions = TestViewModel(of: QuizQuestions()) {
            $0[QuizDraftStore.self] = draftStore
            $0[QuizStore.self] = QuizStore(api: .instant)
        }

        await questions.trigger(.appeared)
        await questions.receive(.draftChanged(QuizDraft()))
        await details.trigger(.titleChanged("Europe")) { $0.title = "Europe" }
        await questions.receive(.draftChanged(QuizDraft(title: "Europe"))) { $0.title = "Europe" }

        questions.close()
        await questions.finish()
        await details.finish()
    }

    @Test func savingAddsTheQuizToTheStore() async {
        let draftStore = QuizDraftStore()
        draftStore.draft.update { $0 = QuizDraft(title: " Europe  ", questions: [capital]) }
        let quizStore = QuizStore(api: .instant)
        quizStore.quizzes.update { $0 = Quiz.samples }
        let questions = TestViewModel(of: QuizQuestions(), initialState: .init(questions: [capital])) {
            $0[QuizDraftStore.self] = draftStore
            $0[QuizStore.self] = quizStore
        }

        await questions.trigger(.saveTapped) { $0.isSaving = true }
        await questions.trigger(.saveTapped)   // a second tap while saving: nothing happens
        await questions.receive(.saved) { $0.isSaving = false }
        questions.receiveNavigation(to: .quizList)
        await questions.finish()

        #expect(quizStore.quizzes.value.last == Quiz(id: 3, title: "Europe", questions: [capital]))   // trimmed
    }

    @Test func aFailedSaveShowsAnError() async {
        struct Offline: Error {}
        let failingStore = QuizStore(api: QuizAPI(fetchQuizzes: { [] }, create: { _, _ in throw Offline() }))
        let questions = TestViewModel(of: QuizQuestions(), initialState: .init(questions: [capital])) {
            $0[QuizDraftStore.self] = QuizDraftStore()
            $0[QuizStore.self] = failingStore
        }

        await questions.trigger(.saveTapped) { $0.isSaving = true }
        await questions.receive(.saveFailed("Could not save the quiz.")) {
            $0.isSaving = false
            $0.errorMessage = "Could not save the quiz."
        }
        await questions.finish()
    }

    @Test func theChosenCorrectAnswerIsAdded() async {
        let draftStore = QuizDraftStore()
        let questions = TestViewModel(
            of: QuizQuestions(),
            initialState: .init(questionText: "Capital of Italy?", answers: ["Milan", "Turin", "Rome"])
        ) {
            $0[QuizDraftStore.self] = draftStore
            $0[QuizStore.self] = QuizStore(api: .instant)
        }

        await questions.trigger(.correctAnswerChanged(2)) { $0.correctAnswer = 2 }
        await questions.trigger(.addQuestionTapped) {
            $0.questionText = ""
            $0.answers = ["", "", ""]
            $0.correctAnswer = 0
        }

        #expect(draftStore.draft.value.questions.first?.correctAnswer == 2)
        await questions.finish()
    }

    @Test func anIncompleteQuestionIsNotAdded() async {
        let draftStore = QuizDraftStore()
        let questions = TestViewModel(of: QuizQuestions(), initialState: .init(questionText: "Capital of Italy?")) {
            $0[QuizDraftStore.self] = draftStore
            $0[QuizStore.self] = QuizStore(api: .instant)
        }

        await questions.trigger(.addQuestionTapped)   // no answers yet: nothing happens

        #expect(draftStore.draft.value.questions.isEmpty)
        await questions.finish()
    }

    @Test func nextNeedsATitle() async {
        let details = TestViewModel(of: QuizDetails()) { $0[QuizDraftStore.self] = QuizDraftStore() }

        await details.trigger(.titleChanged("  ")) { $0.title = "  " }
        await details.trigger(.nextTapped)   // only spaces: nothing happens
        await details.finish()
    }

    @Test func cancellingGoesBack() async {
        let details = TestViewModel(of: QuizDetails()) { $0[QuizDraftStore.self] = QuizDraftStore() }

        await details.trigger(.cancelTapped)

        details.receiveNavigation(to: .previousScreen)
        await details.finish()
    }
}
