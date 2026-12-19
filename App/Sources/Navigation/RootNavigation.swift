import DesignSystem
import EMCore
import SwiftUI

/// The window: the sidebar, and the screen for the area it has chosen. It is the
/// only place that knows which screen belongs to which area.
struct RootNavigation: View {
    let compositionRoot: CompositionRoot
    let onSwitchAccount: () -> Void

    /// Never nil: the sidebar list reports nil when it is dragged shut, and
    /// that must not forget where the user was.
    @State private var area: Area = .today
    @State private var todayCount = 0

    var body: some View {
        NavigationSplitView {
            compositionRoot.navigationUIAssembler.makeSidebar(
                selection: Binding(get: { area }, set: { if let newArea = $0 { area = newArea } }),
                viewer: compositionRoot.viewer,
                todayCount: todayCount,
                onSwitchAccount: onSwitchAccount
            )
        } detail: {
            let isHead = if case .headOfEngineering = compositionRoot.viewer.role { true } else { false }
            switch area {
            case .today:
                if isHead {
                    compositionRoot.todayUIAssembler.makeTodayRollupScreen()
                } else {
                    compositionRoot.todayUIAssembler.makeTodayScreen()
                }
            case .engineering:
                if isHead {
                    compositionRoot.engineeringUIAssembler.makeEngineeringRollupScreen()
                } else {
                    compositionRoot.engineeringUIAssembler.makeEngineeringScreen()
                }
            case .service:
                if isHead {
                    compositionRoot.serviceUIAssembler.makeServiceRollupScreen()
                } else {
                    compositionRoot.serviceUIAssembler.makeServiceScreen()
                }
            case .people:
                if isHead {
                    compositionRoot.peopleUIAssembler.makePeopleRollupScreen()
                } else {
                    compositionRoot.peopleUIAssembler.makePeopleScreen()
                }
            case .finance:
                if isHead {
                    compositionRoot.financeUIAssembler.makeFinanceRollupScreen()
                } else {
                    compositionRoot.financeUIAssembler.makeFinanceScreen()
                }
            case .delivery:
                if isHead {
                    compositionRoot.deliveryUIAssembler.makeDeliveryRollupScreen()
                } else {
                    compositionRoot.deliveryUIAssembler.makeDeliveryScreen()
                }
            case .security:
                if isHead {
                    compositionRoot.securityUIAssembler.makeSecurityRollupScreen()
                } else {
                    compositionRoot.securityUIAssembler.makeSecurityScreen()
                }
            case .myActions:
                compositionRoot.actionsUIAssembler.makeActionsScreen()
            case .goals:
                compositionRoot.goalsUIAssembler.makeGoalsScreen()
            case .risks:
                compositionRoot.risksUIAssembler.makeRisksScreen()
            case let area:
                compositionRoot.navigationUIAssembler.makeAreaPlaceholder(area: area)
            }
        }
        .dsAppearance()
        .task {
            for await count in compositionRoot.observeAttentionCount() {
                todayCount = count
            }
        }
    }
}
