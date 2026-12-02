import CreateQuiz
import Play
import Quizzes

/// Every place the app can go: each feature's routes, wrapped. Only `AppView` knows about it.
enum AppRoute: Hashable {
    case quizzes(QuizzesRoute)
    case play(PlayRoute)
    case createQuiz(CreateQuizRoute)
}
