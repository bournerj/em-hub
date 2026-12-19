import RisksComponent
import SwiftUI

/// Builds the Risks and decisions screen with its real dependencies. The app's
/// navigation calls this without needing to know about view models or use cases.
public struct RisksUIAssembler {
    private let risksComponentAssembler: RisksComponentAssembler

    public init(risksComponentAssembler: RisksComponentAssembler) {
        self.risksComponentAssembler = risksComponentAssembler
    }

    public func makeRisksScreen() -> some View {
        RisksRoot(
            loadRisks: risksComponentAssembler.loadRisks, changeRiskLevel: risksComponentAssembler.changeRiskLevel,
            addRiskMitigation: risksComponentAssembler.addRiskMitigation, acknowledgeRisk: risksComponentAssembler.acknowledgeRisk
        )
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct RisksRoot: View {
    @State private var viewModel: RealRisksViewModel

    init(
        loadRisks: any LoadRisks, changeRiskLevel: any ChangeRiskLevel, addRiskMitigation: any AddRiskMitigation,
        acknowledgeRisk: any AcknowledgeRisk
    ) {
        _viewModel = State(initialValue: RealRisksViewModel(
            loadRisks: loadRisks, changeRiskLevel: changeRiskLevel, addRiskMitigation: addRiskMitigation,
            acknowledgeRisk: acknowledgeRisk
        ))
    }

    var body: some View {
        RisksScreen(viewModel: viewModel)
    }
}
