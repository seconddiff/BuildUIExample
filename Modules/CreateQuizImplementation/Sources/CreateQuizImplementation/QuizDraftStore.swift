import BuildUI
import QuizKit

/// A quiz being created, before it is saved.
nonisolated struct QuizDraft: Equatable, Sendable {
    var title = ""
    var questions: [Question] = []
}

/// The draft both screens of the "create quiz" sheet work on.
///
/// Scoped: the sheet is presented with a fresh one,
/// `router.present(.createQuiz(.details), withDependencies: CreateQuizFeature.newDraft)`, so every
/// screen in the sheet shares it, and it is gone when the sheet closes.
final class QuizDraftStore: DependencyKey {
    let draft = Shared(QuizDraft())

    static let liveValue = QuizDraftStore()
    static let testValue = QuizDraftStore()
}
