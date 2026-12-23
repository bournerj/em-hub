import ActionsComponent
import ActionsUI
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
    @State private var addRequest: AddActionRequest?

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
                    compositionRoot.todayUIAssembler.makeTodayRollupScreen { addAction(from: .escalation) }
                } else {
                    compositionRoot.todayUIAssembler.makeTodayScreen { addAction(from: $0.actionSource) }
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
                    compositionRoot.serviceUIAssembler.makeServiceScreen { addAction(from: .area(.service)) }
                }
            case .people:
                if isHead {
                    compositionRoot.peopleUIAssembler.makePeopleRollupScreen()
                } else {
                    compositionRoot.peopleUIAssembler.makePeopleScreen { addAction(from: .area(.people)) }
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
                    compositionRoot.deliveryUIAssembler.makeDeliveryScreen { addAction(from: .area(.delivery)) }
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
                compositionRoot.risksUIAssembler.makeRisksScreen { addAction(from: .area(.risks)) }
            }
        }
        .modifier(compositionRoot.actionsUIAssembler.makeAddActionPresenter(request: $addRequest))
        .dsAppearance()
        .task {
            for await count in compositionRoot.observeAttentionCount() {
                todayCount = count
            }
        }
    }

    /// Opens the form for a new action about something on the screen. It starts
    /// due tomorrow, which leaves time to do it.
    private func addAction(from source: ActionSource?) {
        addRequest = AddActionRequest(source: source, dueInDays: 1)
    }
}

extension Area {
    /// Where an action about something in this area comes from. Today and My
    /// actions only gather things from the other areas, so they have none.
    var actionSource: ActionSource? { ActionArea(rawValue: rawValue).map { .area($0) } }
}
