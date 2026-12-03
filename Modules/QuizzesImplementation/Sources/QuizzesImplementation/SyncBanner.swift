import BuildUI
import QuizKit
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
            return .cancel(id: "hide")   // one tick is enough
        }
    }

    /// Hides the banner at the next tick, about a second from now.
    private func hideSoon() -> Command<Self> {
        .listen(to: ticker.ticks(), onEach: { _ in .hideTimerFired })
            .cancellable(id: "hide", cancelInFlight: true)
    }
}

struct SyncBannerView: View {
    @State var model: ViewModelOf<SyncBanner>

    var body: some View {
        ZStack {
            switch model.status {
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
        .padding(.vertical, model.status == .hidden ? 0 : 8)
        .frame(maxWidth: .infinity)
        .background(model.status == .hidden ? AnyShapeStyle(.clear) : AnyShapeStyle(.bar))
        .animation(.default, value: model.status)
        .onLoad { model.trigger(.appeared) }
    }
}

#Preview {
    let syncStore = SyncStore(api: .live)   // pretend: takes a moment, sometimes fails
    SyncBannerView(model: ViewModel(of: SyncBanner(), withDependencies: { $0[SyncStore.self] = syncStore }))
        .task { await syncStore.sync([]) }
}
