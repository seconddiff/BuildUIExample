import Foundation
import Networking
import Testing

struct ServerTests {
    private struct Item: Codable, Equatable {
        let name: String
    }

    /// A server that answers every request with `status` and `json`, and keeps the requests.
    private func server(status: Int, json: String, requests: Requests = Requests()) -> Server {
        Server(host: "api.example.com", send: { request in
            await requests.append(request)
            let response = try #require(
                HTTPURLResponse(url: URL(filePath: "/"), statusCode: status, httpVersion: nil, headerFields: nil)
            )
            return (Data(json.utf8), response)
        })
    }

    @Test func getRequestsThePathOnTheHostAndDecodesTheAnswer() async throws {
        let requests = Requests()
        let server = server(status: 200, json: #"[{"name": "Milk"}]"#, requests: requests)

        let items: [Item] = try await server.get("/items")

        #expect(items == [Item(name: "Milk")])
        let request = try #require(await requests.all.first)
        #expect(request.httpMethod == "GET")
        #expect(request.url?.absoluteString == "https://api.example.com/items")
    }

    @Test func postSendsTheBodyAsJSON() async throws {
        let requests = Requests()
        let server = server(status: 201, json: #"{"name": "Milk"}"#, requests: requests)

        let created: Item = try await server.post("/items", body: Item(name: "Milk"))

        #expect(created == Item(name: "Milk"))
        let request = try #require(await requests.all.first)
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(try JSONDecoder().decode(Item.self, from: try #require(request.httpBody)) == Item(name: "Milk"))
    }

    @Test func anErrorStatusThrowsIt() async {
        let server = server(status: 404, json: "")

        await #expect(throws: ServerError.status(404)) { let _: [Item] = try await server.get("/items") }
    }

    @Test func anAnswerThatIsNotHTTPIsInvalid() async {
        let response = URLResponse(
            url: URL(filePath: "/"),
            mimeType: nil,
            expectedContentLength: 0,
            textEncodingName: nil
        )
        let server = Server(host: "api.example.com", send: { _ in (Data(), response) })

        await #expect(throws: ServerError.invalidResponse) { let _: [Item] = try await server.get("/items") }
    }

    @Test func JSONItCannotReadThrowsADecodingError() async {
        let server = server(status: 200, json: #"[{"title": "Milk"}]"#)   // no "name"

        await #expect(throws: DecodingError.self) { let _: [Item] = try await server.get("/items") }
    }

    @Test func aPathWithDotSegmentsIsNeverSent() async {
        let requests = Requests()
        let server = server(status: 200, json: "[]", requests: requests)

        for path in ["/users/../admin", "/users/./me", "/.."] {
            await #expect(throws: ServerError.invalidRequest) { let _: [Item] = try await server.get(path) }
        }
        #expect(await requests.all.isEmpty)
    }

    @Test func queryValuesAreEncoded() async throws {
        let requests = Requests()
        let server = server(status: 200, json: "[]", requests: requests)

        let _: [Item] = try await server.get("/items", query: ["name": "a&b=c", "page": "2"])

        let request = try #require(await requests.all.first)
        #expect(request.url?.absoluteString == "https://api.example.com/items?name=a%26b%3Dc&page=2")
    }

    @Test func beingOfflineThrowsOffline() async {
        let server = Server(host: "api.example.com", send: { _ in throw URLError(.notConnectedToInternet) })

        await #expect(throws: ServerError.offline) { let _: [Item] = try await server.get("/items") }
    }
}

/// The requests a test server received.
private actor Requests {
    private(set) var all: [URLRequest] = []

    func append(_ request: URLRequest) {
        all.append(request)
    }
}
