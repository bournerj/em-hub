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
            reopenAction: actionsComponentAssembler.reopenAction, addAction: actionsComponentAssembler.addAction
        )
    }

    /// Lets another screen add an action to the viewer's list. The form shows
    /// whenever `request` is set.
    public func makeAddActionPresenter(request: Binding<AddActionRequest?>) -> AddActionPresenter {
        AddActionPresenter(request: request, addAction: actionsComponentAssembler.addAction, onAdded: {})
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct ActionsRoot: View {
    @State private var viewModel: RealActionsViewModel

    private let addAction: any AddAction

    init(loadActions: any LoadActions, completeAction: any CompleteAction, reopenAction: any ReopenAction, addAction: any AddAction) {
        self.addAction = addAction
        _viewModel = State(initialValue: RealActionsViewModel(loadActions: loadActions, completeAction: completeAction, reopenAction: reopenAction))
    }

    var body: some View {
        ActionsScreen(viewModel: viewModel, addAction: addAction)
    }
}
