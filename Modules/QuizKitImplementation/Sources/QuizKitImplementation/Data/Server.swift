import Foundation

/// What can go wrong talking to the server, whatever the request.
nonisolated enum ServerError: Error, Equatable {
    case offline
    case invalidResponse
    case status(Int)
}

/// The quiz backend: builds requests, sends them, checks the answer and decodes it.
nonisolated struct Server: Sendable {
    let host: String
    var send: @Sendable (URLRequest) async throws -> (Data, URLResponse) = {
        try await URLSession.shared.data(for: $0)
    }

    /// The server the app talks to. There is no real one, so a `PretendBackend` answers in its
    /// place; with a real server, leave out `send` and `URLSession` sends the requests.
    static let quizzes: Server = {
        let backend = PretendBackend(delay: .milliseconds(600))
        return Server(host: "quizzes.example.com", send: { try await backend.respond(to: $0) })
    }()

    func get<Response: Decodable>(_ path: String) async throws -> Response {
        try JSONDecoder().decode(Response.self, from: try await data(for: request(path, method: "GET")))
    }

    func post<Response: Decodable>(_ path: String, body: some Encodable) async throws -> Response {
        var request = try request(path, method: "POST")
        request.httpBody = try JSONEncoder().encode(body)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return try JSONDecoder().decode(Response.self, from: try await data(for: request))
    }

    private func request(_ path: String, method: String) throws -> URLRequest {
        var components = URLComponents()
        components.scheme = "https"
        components.host = host
        components.path = path
        guard let url = components.url else {
            throw ServerError.invalidResponse
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        return request
    }

    private func data(for request: URLRequest) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await send(request)
        } catch let error as URLError where error.code == .notConnectedToInternet {
            throw ServerError.offline
        }
        guard let status = (response as? HTTPURLResponse)?.statusCode else {
            throw ServerError.invalidResponse
        }
        guard (200..<300).contains(status) else {
            throw ServerError.status(status)
        }
        return data
    }
}
