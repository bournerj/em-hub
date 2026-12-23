import EMCore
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
    /// - Parameter onAddAction: Opens the form for a new action that comes from an escalation.
    public func makeTodayRollupScreen(onAddAction: @escaping () -> Void) -> some View {
        TodayRollupRoot(
            loadTodayRollup: todayComponentAssembler.loadTodayRollup,
            acknowledgeHeadItem: todayComponentAssembler.acknowledgeHeadItem,
            replyToHeadItem: todayComponentAssembler.replyToHeadItem,
            onAddAction: onAddAction
        )
    }

    /// What needs the manager today.
    /// - Parameter onAddAction: Opens the form for a new action in an item's area.
    public func makeTodayScreen(onAddAction: @escaping (Area) -> Void) -> some View {
        TodayRoot(todayComponentAssembler: todayComponentAssembler, onAddAction: onAddAction)
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct TodayRoot: View {
    @State private var viewModel: RealTodayViewModel
    private let onAddAction: (Area) -> Void

    init(todayComponentAssembler: TodayComponentAssembler, onAddAction: @escaping (Area) -> Void) {
        self.onAddAction = onAddAction
        _viewModel = State(initialValue: RealTodayViewModel(
            observeToday: todayComponentAssembler.observeToday,
            refreshToday: todayComponentAssembler.refreshToday,
            escalateItem: todayComponentAssembler.escalateItem,
            replyToEscalation: todayComponentAssembler.replyToEscalation
        ))
    }

    var body: some View {
        TodayScreen(viewModel: viewModel, onAddAction: onAddAction)
    }
}

private struct TodayRollupRoot: View {
    @State private var viewModel: RealTodayRollupViewModel
    private let onAddAction: () -> Void

    init(
        loadTodayRollup: any LoadTodayRollup, acknowledgeHeadItem: any AcknowledgeHeadItem, replyToHeadItem: any ReplyToHeadItem,
        onAddAction: @escaping () -> Void
    ) {
        self.onAddAction = onAddAction
        _viewModel = State(initialValue: RealTodayRollupViewModel(
            loadTodayRollup: loadTodayRollup, acknowledgeHeadItem: acknowledgeHeadItem, replyToHeadItem: replyToHeadItem
        ))
    }

    var body: some View {
        TodayRollupScreen(viewModel: viewModel, onAddAction: onAddAction)
    }
}
