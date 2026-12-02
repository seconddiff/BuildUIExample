import Foundation

/// What can go wrong talking to the server, whatever the request.
public nonisolated enum ServerError: Error, Equatable {
    case offline
    case invalidResponse
    case status(Int)
}

/// A backend: builds requests, sends them, checks the answer and decodes it.
public nonisolated struct Server: Sendable {
    /// The backend's host name, such as `api.example.com`. Requests go to it over HTTPS.
    public let host: String
    private let send: @Sendable (URLRequest) async throws -> (Data, URLResponse)

    /// - Parameters:
    ///   - host: The backend's host name.
    ///   - send: Sends a request and returns the answer. `URLSession` when left out; tests and
    ///     pretend backends answer here instead.
    public init(
        host: String,
        send: @escaping @Sendable (URLRequest) async throws -> (Data, URLResponse) = {
            try await URLSession.shared.data(for: $0)
        }
    ) {
        self.host = host
        self.send = send
    }

    /// Gets `path` and decodes the JSON answer.
    public func get<Response: Decodable>(_ path: String) async throws -> Response {
        try JSONDecoder().decode(Response.self, from: try await data(for: request(path, method: "GET")))
    }

    /// Posts `body` as JSON to `path` and decodes the JSON answer.
    public func post<Response: Decodable>(_ path: String, body: some Encodable) async throws -> Response {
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
