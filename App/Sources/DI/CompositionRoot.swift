import DeliveryComponent
import DeliveryUI
import EngineeringComponent
import EngineeringUI
import FinanceComponent
import FinanceUI
import NavigationUI
import PeopleComponent
import PeopleUI
import ActionsComponent
import ActionsUI
import GoalsComponent
import GoalsUI
import LocalStore
import RisksComponent
import RisksUI
import SecurityComponent
import SecurityUI
import ServiceComponent
import ServiceUI
import SessionComponent
import TodayComponent
import TodayUI

/// The one place where every module gets wired together, for one signed-in
/// account. Signing in as someone else builds a new one, so nothing from the
/// last account is left behind.
///
/// Component assemblers are created first, then handed to the UI assemblers
/// that need them. No module creates its own dependencies, which keeps each one
/// testable on its own.
final class CompositionRoot {
    /// Who is signed in.
    let viewer: Viewer
    private let database: LocalDatabase
    private let reportsToName: String?

    /// - Parameters:
    ///   - reportsToName: The name of the person the viewer reports to, if any.
    ///   - database: The local database that holds the app's own records.
    init(viewer: Viewer, reportsToName: String?, database: LocalDatabase) {
        self.viewer = viewer
        self.reportsToName = reportsToName
        self.database = database
    }

    // MARK: Components

    /// Made-up data, standing in until Jira, GitHub and the other sources are
    /// connected. Replace the source here; nothing else needs to change.
    /// Escalations are kept in the local database, so every account sees the
    /// same conversations. The figures and items are still made up.
    private lazy var todayComponentAssembler = TodayComponentAssembler(
        source: .local(
            database,
            identity: TodayIdentity(
                accountID: viewer.id, name: viewer.name,
                team: { if case .engineeringManager(let team) = viewer.role { team } else { "" } }(),
                reportsTo: viewer.reportsTo, reportsToName: reportsToName
            ),
            delay: .milliseconds(600)
        )
    )

    private lazy var engineeringComponentAssembler = EngineeringComponentAssembler(source: .sample(delay: .seconds(1)))

    /// An engineering manager sees their own team's web uptime; the Head of
    /// Engineering sees each team's on the rollup.
    private lazy var serviceComponentAssembler = ServiceComponentAssembler(
        source: .local(database, delay: .milliseconds(600)),
        team: { if case .engineeringManager(let team) = viewer.role { team } else { nil } }()
    )

    /// Personal information goes only to the engineering manager. The Head of
    /// Engineering's People data would be rolled-up gaps with no names, which is
    /// a separate view; until it exists this assembler refuses to load anything.
    private lazy var peopleComponentAssembler = PeopleComponentAssembler(
        source: .sample(delay: .seconds(1)),
        audience: {
            switch viewer.role {
            case .engineeringManager: .engineeringManager
            case .headOfEngineering: .headOfEngineering
            }
        }()
    )

    private lazy var financeComponentAssembler = FinanceComponentAssembler(source: .local(database, delay: .milliseconds(600)))

    /// An engineering manager sees their own team's lead time; the Head of
    /// Engineering sees each team's on the rollup, never ranked.
    private lazy var deliveryComponentAssembler = DeliveryComponentAssembler(
        source: .local(database, delay: .milliseconds(600)),
        team: { if case .engineeringManager(let team) = viewer.role { team } else { nil } }()
    )

    /// The engineering manager sees their own team's log; the Head of
    /// Engineering sees only what was shared or escalated.
    private lazy var risksComponentAssembler = RisksComponentAssembler(
        source: .local(database, delay: .milliseconds(600)),
        audience: {
            switch viewer.role {
            case .engineeringManager(let team): .engineeringManager(team: team)
            case .headOfEngineering: .headOfEngineering
            }
        }()
    )

    /// The engineering manager sees their own team's objectives; the Head of
    /// Engineering sees every team's.
    private lazy var goalsComponentAssembler = GoalsComponentAssembler(
        source: .local(database, delay: .milliseconds(600)),
        audience: {
            switch viewer.role {
            case .engineeringManager(let team): .engineeringManager(team: team)
            case .headOfEngineering: .headOfEngineering
            }
        }()
    )

    /// The viewer's own list. Its grouping differs for the Head of Engineering.
    private lazy var actionsComponentAssembler = ActionsComponentAssembler(
        source: .local(database, accountID: viewer.id, delay: .milliseconds(600)),
        audience: {
            switch viewer.role {
            case .engineeringManager: .engineeringManager
            case .headOfEngineering: .headOfEngineering
            }
        }()
    )

    private lazy var securityComponentAssembler = SecurityComponentAssembler(source: .sample(delay: .seconds(1)))

    // MARK: Exposed to the app

    /// How many items are waiting on Today, for the sidebar.
    var observeAttentionCount: any ObserveAttentionCount {
        todayComponentAssembler.observeAttentionCount
    }

    // MARK: UI

    lazy var todayUIAssembler = TodayUIAssembler(todayComponentAssembler: todayComponentAssembler)
    lazy var engineeringUIAssembler = EngineeringUIAssembler(engineeringComponentAssembler: engineeringComponentAssembler)
    lazy var serviceUIAssembler = ServiceUIAssembler(serviceComponentAssembler: serviceComponentAssembler)
    lazy var peopleUIAssembler = PeopleUIAssembler(peopleComponentAssembler: peopleComponentAssembler)
    lazy var financeUIAssembler = FinanceUIAssembler(financeComponentAssembler: financeComponentAssembler)
    lazy var deliveryUIAssembler = DeliveryUIAssembler(deliveryComponentAssembler: deliveryComponentAssembler)
    lazy var actionsUIAssembler = ActionsUIAssembler(actionsComponentAssembler: actionsComponentAssembler)
    lazy var goalsUIAssembler = GoalsUIAssembler(goalsComponentAssembler: goalsComponentAssembler)
    lazy var risksUIAssembler = RisksUIAssembler(risksComponentAssembler: risksComponentAssembler)
    lazy var securityUIAssembler = SecurityUIAssembler(securityComponentAssembler: securityComponentAssembler)
    lazy var navigationUIAssembler = NavigationUIAssembler()
}
