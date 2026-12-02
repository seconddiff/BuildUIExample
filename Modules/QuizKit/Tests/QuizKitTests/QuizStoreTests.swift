import QuizKit
import Testing

@MainActor
struct QuizStoreTests {
    @Test func refreshingKeepsCreatedQuizzes() async throws {
        let store = QuizStore(api: .instant)
        try await store.load()
        let europe = try await store.add(title: "Europe", questions: [])
        try await store.load()   // what pull to refresh does
        #expect(store.quizzes.value.contains(europe))
    }

    @Test func twoSavesAtOnceGetDifferentIDs() async throws {
        let store = QuizStore(api: .instant)
        async let first = store.add(title: "A", questions: [])
        async let second = store.add(title: "B", questions: [])
        let ids = try await [first.id, second.id]
        #expect(Set(ids).count == 2)
    }
}
