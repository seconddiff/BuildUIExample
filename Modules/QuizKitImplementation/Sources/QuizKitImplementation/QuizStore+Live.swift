import BuildUI
import QuizKit

/// The quiz store the app uses, backed by the quiz server through the data layer in `Data/`.
///
/// Features never link this module: they read `QuizStore` through `QuizKit`, and get this value
/// because the app links it. `@retroactive`: `QuizStore` and `DependencyKey` come from other
/// packages, and only this module gives `QuizStore` its live value.
extension QuizStore: @retroactive DependencyKey {
    public static let liveValue = QuizStore(api: .live(server: .quizzes))
}
