import GoalsComponent
import SwiftUI

/// Builds the Goals screen with its real dependencies. The app's navigation
/// calls this without needing to know about view models or use cases.
public struct GoalsUIAssembler {
    private let goalsComponentAssembler: GoalsComponentAssembler

    public init(goalsComponentAssembler: GoalsComponentAssembler) {
        self.goalsComponentAssembler = goalsComponentAssembler
    }

    public func makeGoalsScreen() -> some View {
        GoalsRoot(loadGoals: goalsComponentAssembler.loadGoals)
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct GoalsRoot: View {
    @State private var viewModel: RealGoalsViewModel

    init(loadGoals: any LoadGoals) {
        _viewModel = State(initialValue: RealGoalsViewModel(loadGoals: loadGoals))
    }

    var body: some View {
        GoalsScreen(viewModel: viewModel)
    }
}
