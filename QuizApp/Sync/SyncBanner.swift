import BuildUI
import SwiftUI

/// A small banner that shows what syncing is doing. It only listens: anything can start a sync.
struct SyncBanner: Updater {
    enum Status: Equatable {
        case hidden
        case syncing
        case synced
        case failed(String)
    }

    struct State: DefaultStateEquatable {
        var status = Status.hidden
    }

    enum Action: Equatable {
        case appeared
        case syncEventReceived(SyncEvent)
        case hideTimerFired
    }

    @Dependency(SyncStore.self) var syncStore
    @Dependency(Ticker.self) var ticker

    func update(_ state: inout State, with action: Action) -> Command<Self> {
        switch action {
        case .appeared:
            return .listen(to: syncStore.events.values(), onEach: Action.syncEventReceived)
                .cancellable(id: "sync", cancelInFlight: true)

        case .syncEventReceived(.started):
            state.status = .syncing
            return .cancel(id: "hide")   // a new sync: keep showing

        case .syncEventReceived(.finished):
            state.status = .synced
            return hideSoon()

        case .syncEventReceived(.failed(let reason)):
            state.status = .failed(reason)
            return hideSoon()

        case .hideTimerFired:
            state.status = .hidden
            return .none
        }
    }

    /// Hides the banner at the next tick, about a second from now.
    private func hideSoon() -> Command<Self> {
        .run { [ticker] trigger in
            for await _ in ticker.ticks() {
                await trigger(.hideTimerFired)
                return
            }
        }
        .cancellable(id: "hide", cancelInFlight: true)
    }
}

struct SyncBannerView: View {
    @State var provider: ViewStateProviderOf<SyncBanner>

    var body: some View {
        ZStack {
            switch provider.status {
            case .hidden:
                EmptyView()
            case .syncing:
                Label("Syncing…", systemImage: "arrow.triangle.2.circlepath")
            case .synced:
                Label("Synced", systemImage: "checkmark.circle")
            case .failed(let reason):
                Label(reason, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red)
            }
        }
        .font(.footnote)
        .padding(.vertical, provider.status == .hidden ? 0 : 8)
        .frame(maxWidth: .infinity)
        .background(provider.status == .hidden ? AnyShapeStyle(.clear) : AnyShapeStyle(.bar))
        .animation(.default, value: provider.status)
        .onLoad { provider.trigger(.appeared) }
    }
}
