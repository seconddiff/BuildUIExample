import BuildUI
import SwiftUI

/// Plays a quiz: one question at a time, each with a countdown.
struct PlayQuiz: Updater {
    static let secondsPerQuestion = 10

    struct State: Equatable {
        let quizID: Quiz.ID
        var quiz: Quiz?
        var questionIndex = 0
        var score = 0
        var secondsLeft = PlayQuiz.secondsPerQuestion

        var question: Question? {
            quiz.flatMap { $0.questions.indices.contains(questionIndex) ? $0.questions[questionIndex] : nil }
        }
    }

    enum Action: Equatable {
        case appeared
        case answerTapped(Int)
        case ticked
        case quitTapped
    }

    enum NavigationAction: Equatable {
        case results(quizID: Quiz.ID, score: Int, total: Int)
        case previousScreen
    }

    @Dependency(QuizStore.self) var quizStore
    @Dependency(Ticker.self) var ticker

    func update(_ state: inout State, with action: Action) -> Command<Self> {
        switch action {
        case .appeared:
            state.quiz = quizStore.quizzes.value.first { $0.id == state.quizID }
            guard state.question != nil else {
                return .navigate(to: .previousScreen)   // not found, or no questions
            }
            return startTimer(&state)

        case .answerTapped(let answer):
            if answer == state.question?.correctAnswer {
                state.score += 1
            }
            return nextQuestion(&state)

        case .ticked:
            state.secondsLeft -= 1
            return state.secondsLeft > 0 ? .none : nextQuestion(&state)   // time's up: no point

        case .quitTapped:
            return .merge(.cancel(id: "timer"), .navigate(to: .previousScreen))
        }
    }

    private func nextQuestion(_ state: inout State) -> Command<Self> {
        state.questionIndex += 1
        guard state.question != nil else {
            let total = state.quiz?.questions.count ?? 0
            return .merge(.cancel(id: "timer"), .navigate(to: .results(quizID: state.quizID, score: state.score, total: total)))
        }
        return startTimer(&state)
    }

    /// Starts the countdown again: `cancelInFlight` stops the previous question's timer.
    private func startTimer(_ state: inout State) -> Command<Self> {
        state.secondsLeft = Self.secondsPerQuestion
        return .listen(to: ticker.ticks(), onEach: { _ in .ticked })
            .cancellable(id: "timer", cancelInFlight: true)
    }
}

struct PlayQuizView: View {
    @State var provider: ViewStateProviderOf<PlayQuiz>

    var body: some View {
        VStack(spacing: 24) {
            if let question = provider.question {
                Text("\(provider.secondsLeft)s")
                    .font(.largeTitle.monospacedDigit())
                    .foregroundStyle(provider.secondsLeft <= 3 ? .red : .primary)
                Text(question.text)
                    .font(.title2)
                ForEach(question.answers.indices, id: \.self) { index in
                    Button(question.answers[index]) {
                        provider.trigger(.answerTapped(index))
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding()
        .navigationTitle(provider.quiz?.title ?? "")
        .navigationBarBackButtonHidden()
        .toolbar {
            Button("Quit") { provider.trigger(.quitTapped) }
        }
        .onLoad { provider.trigger(.appeared) }
    }
}

#Preview {
    NavigationStack {
        PlayQuizView(provider: ViewStateProvider(
            of: PlayQuiz(),
            initialState: .init(quizID: 1),
            withDependencies: { $0[QuizStore.self] = .previewWithSamples }
        ))
    }
}
