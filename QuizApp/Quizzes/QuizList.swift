import BuildUI
import SwiftUI

/// The first screen: every quiz, kept up to date by the store.
struct QuizList: Updater {
    struct State: DefaultStateEquatable {
        var quizzes: [Quiz] = []
        var isLoading = false
        var errorMessage: String?
    }

    enum Action: Equatable {
        case appeared
        case refreshRequested
        case quizzesChanged([Quiz])
        case loaded
        case loadFailed(String)
        case quizTapped(Quiz.ID)
        case createTapped
        case syncTapped
    }

    enum NavigationAction: Equatable {
        case quiz(id: Quiz.ID)
        case createQuiz
    }

    @Dependency(QuizStore.self) var quizStore
    @Dependency(SyncStore.self) var syncStore

    func update(_ state: inout State, with action: Action) -> Command<Self> {
        switch action {
        case .appeared:
            return .listen(to: quizStore.quizzes.values(), onEach: Action.quizzesChanged)
                .cancellable(id: "quizzes", cancelInFlight: true)
        case .refreshRequested:
            state.isLoading = true
            state.errorMessage = nil
            return .run { [quizStore] trigger in
                do {
                    try await quizStore.load()
                    await trigger(.loaded)
                } catch {
                    await trigger(.loadFailed("Could not load quizzes."))
                }
            }
            .cancellable(id: "refresh", cancelInFlight: true)
        case .quizzesChanged(let quizzes):
            state.quizzes = quizzes
            return .none
        case .loaded:
            state.isLoading = false
            return .none
        case .loadFailed(let message):
            state.isLoading = false
            state.errorMessage = message
            return .none
        case .quizTapped(let id):
            return .navigate(to: .quiz(id: id))
        case .createTapped:
            return .navigate(to: .createQuiz)
        case .syncTapped:
            let quizzes = state.quizzes
            return .run { [syncStore] _ in await syncStore.sync(quizzes) }   // the banner shows how it goes
                .cancellable(id: "sync", cancelInFlight: true)
        }
    }
}

struct QuizListView: View {
    @State var provider: ViewStateProviderOf<QuizList>

    var body: some View {
        List(provider.quizzes) { quiz in
            Button {
                provider.trigger(.quizTapped(quiz.id))
            } label: {
                LabeledContent(quiz.title, value: "\(quiz.questions.count) questions")
            }
        }
        .overlay {
            if provider.quizzes.isEmpty {
                if provider.isLoading {
                    ProgressView()
                } else if let errorMessage = provider.errorMessage {
                    ContentUnavailableView(errorMessage, systemImage: "wifi.slash")
                } else {
                    ContentUnavailableView("No Quizzes", systemImage: "questionmark.circle",
                                           description: Text("Tap + to create one."))
                }
            }
        }
        .navigationTitle("Quizzes")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Sync") { provider.trigger(.syncTapped) }
            }
            ToolbarItem(placement: .primaryAction) {
                Button("New Quiz", systemImage: "plus") { provider.trigger(.createTapped) }
            }
        }
        .safeAreaInset(edge: .bottom) {
            // A component with its own provider. It only uses global dependencies, so it can be
            // created here, in the body.
            SyncBannerView(provider: ViewStateProvider(of: SyncBanner()))
        }
        .refreshable { await provider.triggerAndWait(.refreshRequested) }
        .onLoad {
            provider.trigger(.appeared)
            provider.trigger(.refreshRequested)
        }
    }
}

#Preview {
    NavigationStack {
        QuizListView(provider: ViewStateProvider(of: QuizList()))
    }
}
