import Foundation
import PretendBackend
import Testing

struct PretendBackendTests {
    private let backend = PretendBackend(delay: .zero)

    private func request(_ method: String, _ path: String, body: String? = nil) throws -> URLRequest {
        var request = URLRequest(url: try #require(URL(string: "https://quizzes.example.com\(path)")))
        request.httpMethod = method
        request.httpBody = body.map { Data($0.utf8) }
        return request
    }

    private func status(of response: URLResponse) -> Int? {
        (response as? HTTPURLResponse)?.statusCode
    }

    @Test func createdQuizzesGetTheNextIDAndAreKept() async throws {
        let body = #"{"title": "Europe", "questions": []}"#
        let (created, createdResponse) = try await backend.respond(to: request("POST", "/quizzes", body: body))
        let (all, _) = try await backend.respond(to: request("GET", "/quizzes"))

        #expect(status(of: createdResponse) == 201)
        let json = try #require(String(data: created, encoding: .utf8))
        #expect(json.contains(#""id":3"#))
        #expect(try #require(String(data: all, encoding: .utf8)).contains(#""title":"Europe""#))
    }

    @Test func aQuizItCannotReadIsABadRequest() async throws {
        let (_, response) = try await backend.respond(to: request("POST", "/quizzes", body: "{}"))

        #expect(status(of: response) == 400)
    }

    @Test func anUnknownPathIsNotFound() async throws {
        let (_, response) = try await backend.respond(to: request("GET", "/players"))

        #expect(status(of: response) == 404)
    }
}
