import EMCore
import ScreenTesting
import ServiceComponent
import SwiftUI
import Testing

@testable import ServiceUI

private struct Flaky: LoadService, LoadServiceRollup, LoadIncident {
    let real = ServiceComponentAssembler(source: .sample(delay: .zero))
    let first = FailOnce()

    func callAsFunction() async throws(ServiceError) -> ServiceOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadService()
    }

    func callAsFunction() async throws(ServiceError) -> ServiceRollup {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadServiceRollup()
    }

    func callAsFunction(id: String) async throws(ServiceError) -> IncidentDetail {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadIncident(id: id)
    }
}

private struct Fixed: LoadIncident {
    let incident: IncidentDetail
    func callAsFunction(id: String) async throws(ServiceError) -> IncidentDetail { incident }
}

/// The screens as they are drawn, with the component's own made-up data.
@MainActor
struct ServiceScreenTests {
    private let component = ServiceComponentAssembler(source: .sample(delay: .zero), team: "Payments")
    private var assembler: ServiceUIAssembler { ServiceUIAssembler(serviceComponentAssembler: component) }

    @Test func showsTicketsIncidentsAndWhoIsOnCall() async throws {
        let overview = try await component.loadService()
        let screen = HostedScreen(assembler.makeServiceScreen {})
        try await screen.waitFor(try #require(overview.tickets.first).title)
        for ticket in overview.tickets { #expect(screen.spoken.contains(ticket.line)) }
        for incident in overview.incidents { #expect(screen.spoken.contains(incident.line)) }
        for shift in overview.onCall { #expect(screen.spoken.contains(shift.primary)) }
        #expect(screen.spoken.contains(try #require(overview.uptimeHistory).summary))
    }

    @Test func choosingATicketOpensItsPanelAndCloseShutsIt() async throws {
        let ticket = try #require(try await component.loadService().tickets.first)
        let screen = HostedScreen(assembler.makeServiceScreen {})
        try await screen.press(ticket.line)
        try await screen.waitFor(ticket.summary)
        #expect(try screen.control(ticket.line).isSelected)
        for entry in ticket.activity { #expect(screen.spoken.contains(entry.line)) }
        try await screen.press("Close panel")
        try await screen.waitUntilGone(ticket.summary)
    }

    @Test func choosingAnIncidentOpensItsTimelineAndReview() async throws {
        for summary in try await component.loadService().incidents {
            guard let incident = try? await component.loadIncident(id: summary.id) else { continue }
            let screen = HostedScreen(assembler.makeServiceScreen {})
            try await screen.press(summary.line)
            try await screen.waitFor(try #require(incident.timeline.first).text)
            #expect(screen.title == summary.title)
            for followUp in incident.followUps { #expect(screen.spoken.contains(followUp.title)) }
            try await screen.waitFor(incident.review.summary)
            try await screen.press("Close panel")
            try await screen.waitUntilGone(incident.review.summary)
        }
    }

    @Test func theRollupShowsEveryTeamAndMajorIncident() async throws {
        let rollup = try await component.loadServiceRollup()
        let screen = HostedScreen(NavigationStack { assembler.makeServiceRollupScreen() })
        try await screen.waitFor(try #require(rollup.teams.first).team)
        for team in rollup.teams { #expect(screen.spoken.contains(team.team)) }
        for entry in rollup.incidents { #expect(screen.spoken.contains(entry.incident.line)) }
    }

    @Test func tryAgainLoadsTheOverview() async throws {
        let screen = HostedScreen(NavigationStack {
            ServiceScreen(viewModel: RealServiceViewModel(loadService: Flaky()), onAddAction: {}) { _ in }
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadService().tickets.first).title)
    }

    @Test func tryAgainLoadsTheRollup() async throws {
        let screen = HostedScreen(NavigationStack {
            ServiceRollupScreen(viewModel: RealServiceRollupViewModel(loadServiceRollup: Flaky()))
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadServiceRollup().teams.first).team)
    }

    @Test func tryAgainLoadsTheIncident() async throws {
        let incident = try #require(try await component.loadService().incidents.first)
        let screen = HostedScreen(NavigationStack {
            IncidentScreen(
                viewModel: RealIncidentViewModel(id: incident.id, loadIncident: Flaky()),
                route: IncidentRoute(id: incident.id, title: incident.title, date: incident.date)
            ) {}
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadIncident(id: incident.id).timeline.first).text)
    }

    @Test func anIncidentThatIsGoneOffersNoRetry() async throws {
        let screen = HostedScreen(NavigationStack {
            IncidentScreen(
                viewModel: RealIncidentViewModel(id: "nope", loadIncident: component.loadIncident),
                route: IncidentRoute(id: "nope", title: "nope", date: .now)
            ) {}
        })
        try await screen.waitFor(String(localized: ServiceStrings.incidentGone))
        #expect(!screen.spoken.contains("Try again"))
    }

    @Test func anActionCanBeAddedFromATicketAndAnIncident() async throws {
        let overview = try await component.loadService()
        let ticket = try #require(overview.tickets.first), incident = try #require(overview.incidents.first)
        var asked = 0
        let screen = HostedScreen(assembler.makeServiceScreen { asked += 1 })
        try await screen.press(ticket.line)
        try await screen.press("Add action")
        #expect(asked == 1)
        try await screen.press("Close panel")
        try await screen.waitUntilGone("Add action")
        try await screen.press(incident.line)
        try await screen.press("Add action")
        #expect(asked == 2)
    }

    @Test func draggingThePanelShutClearsTheSelection() async throws {
        let ticket = try #require(try await component.loadService().tickets.first)
        let screen = HostedScreen(assembler.makeServiceScreen {})
        try await screen.press(ticket.line)
        try await screen.waitFor(ticket.summary)
        try await screen.dragPanelShut()
        try await screen.waitUntilGone(ticket.summary)
        try await screen.waitUntil("nothing is selected") { try !screen.control(ticket.line).isSelected }
    }

    @Test func theOverviewSaysWhichIncidentsHaveActionsOpen() async throws {
        let incidents = try await component.loadService().incidents
        #expect(Set(incidents.map { $0.actionsOpen > 0 }).count == 2)
        let screen = HostedScreen(assembler.makeServiceScreen {})
        try await screen.waitFor(try #require(incidents.first).line)
        for incident in incidents {
            #expect(try screen.row(incident.line, columns: 3).last
                == HostedScreen.status(incident.actionsOpen.formatted(), incident.actionsOpen > 0 ? .warn : .neutral))
        }
    }

    @Test func theRollupSaysWhichFiguresNeedAttention() async throws {
        let teams = try await component.loadServiceRollup().teams
        #expect(Set(teams.map(\.slaTone)).count > 1)
        let screen = HostedScreen(NavigationStack { assembler.makeServiceRollupScreen() })
        try await screen.waitFor(try #require(teams.first).team)
        for team in teams {
            let cells = try screen.row(team.team, columns: 5)
            #expect(cells.first == HostedScreen.status(ServiceMeasure.percent(team.withinSla, decimals: 0).text, team.slaTone))
            #expect(cells.last == HostedScreen.status(team.outOfHoursPages.formatted(), team.pagesTone))
        }
    }

    /// An incident that is still going, with a follow-up that is late, or neither.
    @Test(arguments: [true, false])
    func anIncidentSaysWhetherItIsOverAndWhatIsLate(isOver: Bool) async throws {
        let incident = IncidentDetail(
            id: "i", title: "i", severity: 1, isResolved: isOver, started: .now, ended: .now, paymentsAffected: 0, shareOfPeriod: 0,
            timeline: [], followUps: [FollowUp(id: "f", title: "A follow-up", owner: "Tom B.", status: .open(due: .now, isPastDue: !isOver))],
            review: IncidentReview(summary: "What we learned", ledBy: "", service: "", errorBudgetUsed: 0, supportTickets: 0, linked: [])
        )
        let screen = HostedScreen(NavigationStack {
            IncidentScreen(
                viewModel: RealIncidentViewModel(id: "i", loadIncident: Fixed(incident: incident)),
                route: IncidentRoute(id: "i", title: "i", date: .now)
            ) {}
        })
        try await screen.waitFor("A follow-up")
        func stat(_ label: LocalizedStringResource, _ value: String, _ caption: String) -> String {
            "\(String(localized: label)), \(value)" + (caption.isEmpty ? "" : ": \(caption)")
        }
        let lines = screen.spoken.components(separatedBy: "\n")
        #expect(lines.contains(stat(
            ServiceStrings.statSeverity, incident.severityText,
            isOver ? String(localized: ServiceStrings.noteResolved) : HostedScreen.status(String(localized: ServiceStrings.noteOngoing), .bad)
        )))
        #expect(lines.contains(stat(
            ServiceStrings.statActionsOpen, "1",
            isOver ? "" : HostedScreen.status(String(localized: ServiceStrings.notePastDue(1)), .bad)
        )))
    }
}
