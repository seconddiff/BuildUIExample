import Networking
import PretendBackend

extension Server {
    /// The server the app talks to. There is no real one, so a `PretendBackend` answers in its
    /// place; with a real server, leave out `send` and `URLSession` sends the requests.
    nonisolated static let quizzes: Server = {
        let backend = PretendBackend(delay: .milliseconds(600))
        return Server(host: "quizzes.example.com", send: { try await backend.respond(to: $0) })
    }()
}
