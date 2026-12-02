/// Every place the app can go. Only the router and `AppView` know about it.
enum AppRoute: Hashable {
    case quiz(id: Quiz.ID)
    case results(quizID: Quiz.ID, score: Int, total: Int)
    case createQuiz
    case createQuestions
}
