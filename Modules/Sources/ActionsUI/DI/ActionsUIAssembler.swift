import ActionsComponent
import SwiftUI

/// Builds the My actions screen with its real dependencies. The app's
/// navigation calls this without needing to know about view models or use cases.
public struct ActionsUIAssembler {
    private let actionsComponentAssembler: ActionsComponentAssembler

    public init(actionsComponentAssembler: ActionsComponentAssembler) {
        self.actionsComponentAssembler = actionsComponentAssembler
    }

    public func makeActionsScreen() -> some View {
        ActionsRoot(
            loadActions: actionsComponentAssembler.loadActions, completeAction: actionsComponentAssembler.completeAction,
            reopenAction: actionsComponentAssembler.reopenAction
        )
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct ActionsRoot: View {
    @State private var viewModel: RealActionsViewModel

    init(loadActions: any LoadActions, completeAction: any CompleteAction, reopenAction: any ReopenAction) {
        _viewModel = State(initialValue: RealActionsViewModel(loadActions: loadActions, completeAction: completeAction, reopenAction: reopenAction))
    }

    var body: some View {
        ActionsScreen(viewModel: viewModel)
    }
}
