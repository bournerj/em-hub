import GoalsComponent
import ScreenTesting
import SwiftUI
import Testing

@testable import GoalsUI

private struct Flaky: LoadGoals {
    let real = GoalsComponentAssembler(source: .sample(delay: .zero), audience: .headOfEngineering)
    let first = FailOnce()

    func callAsFunction() async throws(GoalsError) -> GoalsOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadGoals()
    }
}

/// The screen as it is drawn, with the component's own made-up data.
@MainActor
struct GoalsScreenTests {
    private func component(_ audience: GoalsAudience) -> GoalsComponentAssembler {
        GoalsComponentAssembler(source: .sample(delay: .zero), audience: audience)
    }

    @Test func aManagerSeesTheirTeamsObjectives() async throws {
        let component = component(.engineeringManager(team: "Payments"))
        let overview = try await component.loadGoals()
        let objectives = overview.companyObjectives.flatMap(\.teamObjectives)
        let screen = HostedScreen(NavigationStack { GoalsUIAssembler(goalsComponentAssembler: component).makeGoalsScreen() })
        try await screen.waitFor(try #require(objectives.first).title)
        for objective in objectives { #expect(screen.spoken.contains(objective.title)) }
        #expect(screen.subtitle.contains(overview.period.text))
        // Each one says which company objective it feeds, and what it is measured by.
        #expect(screen.spoken.contains(String(localized: GoalsStrings.feeds(try #require(overview.companyObjectives.first).title))))
    }

    @Test func theHeadOfEngineeringSeesTheLadder() async throws {
        let component = component(.headOfEngineering)
        let overview = try await component.loadGoals()
        let screen = HostedScreen(NavigationStack { GoalsUIAssembler(goalsComponentAssembler: component).makeGoalsScreen() })
        try await screen.waitFor(try #require(overview.companyObjectives.first).title)
        for company in overview.companyObjectives {
            #expect(screen.spoken.contains(company.title))
            for objective in company.teamObjectives { #expect(screen.spoken.contains(objective.title)) }
            #expect(!screen.spoken.contains(String(localized: GoalsStrings.feeds(company.title))))
        }
    }

    @Test func aTeamWithNoObjectivesIsToldSo() async throws {
        let component = component(.engineeringManager(team: "Nobody"))
        let screen = HostedScreen(NavigationStack { GoalsUIAssembler(goalsComponentAssembler: component).makeGoalsScreen() })
        try await screen.waitFor(String(localized: GoalsStrings.noGoals))
    }

    @Test func tryAgainLoadsTheObjectives() async throws {
        let screen = HostedScreen(NavigationStack { GoalsScreen(viewModel: RealGoalsViewModel(loadGoals: Flaky())) })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component(.headOfEngineering).loadGoals().companyObjectives.first).title)
    }
}
