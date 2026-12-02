import Foundation
import QuizKit
import Testing
@testable import QuizKitImplementation

struct QuizAPITests {
    /// A server that answers every request with `status` and `json`.
    private func server(status: Int, json: String) -> Server {
        Server(host: "test", send: { _ in
            let response = try #require(
                HTTPURLResponse(url: URL(filePath: "/"), statusCode: status, httpVersion: nil, headerFields: nil)
            )
            return (Data(json.utf8), response)
        })
    }

    @Test func fetchingDecodesAndMapsTheServersQuizzes() async throws {
        let api = QuizAPI.live(server: server(status: 200, json: #"[{"id": 7, "title": "Rivers"}]"#))

        #expect(try await api.fetchQuizzes() == [Quiz(id: 7, title: "Rivers", questions: [])])
    }

    @Test func aServerErrorReachesTheCaller() async {
        let api = QuizAPI.live(server: server(status: 500, json: ""))

        await #expect(throws: ServerError.status(500)) { try await api.fetchQuizzes() }
    }

    @Test func beingOfflineIsReportedAsOffline() async {
        let api = QuizAPI.live(server: Server(host: "test", send: { _ in throw URLError(.notConnectedToInternet) }))

        await #expect(throws: ServerError.offline) { try await api.fetchQuizzes() }
    }

    @Test func creatingSendsTheQuizAndReturnsItWithItsNewID() async throws {
        let backend = PretendBackend(delay: .zero)
        let api = QuizAPI.live(server: Server(host: "test", send: { try await backend.respond(to: $0) }))
        let question = Question(text: "Capital of Italy?", answers: ["Rome", "Milan"], correctAnswer: 0)

        let europe = try await api.create("Europe", [question])

        #expect(europe == Quiz(id: 3, title: "Europe", questions: [question]))
        #expect(try await api.fetchQuizzes() == Quiz.samples + [europe])
    }
}
