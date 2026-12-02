import BuildUI
import QuizKit

/// The quiz store the app uses. A real app would call its server here; this one uses a pretend
/// server that waits a moment, so loading and saving can be seen.
///
/// Features never link this module: they read `QuizStore` through `QuizKit`, and get this value
/// because the app links it.
extension QuizStore: DependencyKey {
    public static let liveValue = QuizStore(api: .inMemory(delay: .milliseconds(600)))
}
