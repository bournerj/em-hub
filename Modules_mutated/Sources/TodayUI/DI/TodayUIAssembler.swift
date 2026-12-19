import SwiftUI
import TodayComponent

/// Builds this module's screens with their real dependencies. The app's
/// navigation calls this without needing to know about view models or use cases.
public struct TodayUIAssembler {
    private let todayComponentAssembler: TodayComponentAssembler

    public init(todayComponentAssembler: TodayComponentAssembler) {
        self.todayComponentAssembler = todayComponentAssembler
    }

    /// What needs the Head of Engineering today, and how each team is doing.
    public func makeTodayRollupScreen() -> some View {
        TodayRollupRoot(
            loadTodayRollup: todayComponentAssembler.loadTodayRollup,
            acknowledgeHeadItem: todayComponentAssembler.acknowledgeHeadItem,
            replyToHeadItem: todayComponentAssembler.replyToHeadItem
        )
    }

    /// What needs the manager today.
    public func makeTodayScreen() -> some View {
        TodayRoot(todayComponentAssembler: todayComponentAssembler)
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct TodayRoot: View {
    @State private var viewModel: RealTodayViewModel

    init(todayComponentAssembler: TodayComponentAssembler) {
        _viewModel = State(initialValue: RealTodayViewModel(
            observeToday: todayComponentAssembler.observeToday,
            refreshToday: todayComponentAssembler.refreshToday,
            escalateItem: todayComponentAssembler.escalateItem,
            replyToEscalation: todayComponentAssembler.replyToEscalation
        ))
    }

    var body: some View {
        TodayScreen(viewModel: viewModel)
    }
}

private struct TodayRollupRoot: View {
    @State private var viewModel: RealTodayRollupViewModel

    init(loadTodayRollup: any LoadTodayRollup, acknowledgeHeadItem: any AcknowledgeHeadItem, replyToHeadItem: any ReplyToHeadItem) {
        _viewModel = State(initialValue: RealTodayRollupViewModel(
            loadTodayRollup: loadTodayRollup, acknowledgeHeadItem: acknowledgeHeadItem, replyToHeadItem: replyToHeadItem
        ))
    }

    var body: some View {
        TodayRollupScreen(viewModel: viewModel)
    }
}
