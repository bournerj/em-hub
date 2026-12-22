import EMCore
import ScreenTesting
import SecurityComponent
import SwiftUI
import Testing

@testable import SecurityUI

private struct Flaky: LoadSecurity, LoadSecurityRollup {
    let real = SecurityComponentAssembler(source: .sample(delay: .zero))
    let first = FailOnce()

    func callAsFunction() async throws(SecurityError) -> SecurityOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadSecurity()
    }

    func callAsFunction() async throws(SecurityError) -> SecurityRollup {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadSecurityRollup()
    }
}

/// The screens as they are drawn, with the component's own made-up data.
@MainActor
struct SecurityScreenTests {
    private let component = SecurityComponentAssembler(source: .sample(delay: .zero))
    private var assembler: SecurityUIAssembler { SecurityUIAssembler(securityComponentAssembler: component) }

    @Test func showsVulnerabilitiesExpiringItemsAndTasks() async throws {
        let overview = try await component.loadSecurity()
        let screen = HostedScreen(NavigationStack { assembler.makeSecurityScreen() })
        try await screen.waitFor(try #require(overview.vulnerabilities.first).title)
        for vulnerability in overview.vulnerabilities { #expect(screen.spoken.contains(vulnerability.title)) }
        for item in overview.expiring { #expect(screen.spoken.contains(item.name)) }
        for task in overview.tasks { #expect(screen.spoken.contains(task.title)) }
    }

    @Test func choosingAVulnerabilityOpensItsPanelAndCloseShutsIt() async throws {
        let vulnerability = try #require(try await component.loadSecurity().vulnerabilities.first { !$0.progress.isEmpty })
        let screen = HostedScreen(NavigationStack { assembler.makeSecurityScreen() })
        try await screen.press(vulnerability.title)
        try await screen.waitFor(vulnerability.summary)
        #expect(try screen.control(vulnerability.title).isSelected)
        for line in vulnerability.progress { #expect(screen.spoken.contains(line)) }
        try await screen.press("Close panel")
        try await screen.waitUntilGone(vulnerability.summary)
    }

    @Test func theRollupShowsEveryTeamAndAudit() async throws {
        let rollup = try await component.loadSecurityRollup()
        let screen = HostedScreen(NavigationStack { assembler.makeSecurityRollupScreen() })
        try await screen.waitFor(try #require(rollup.teams.first).team)
        for team in rollup.teams { #expect(screen.spoken.contains(team.team)) }
        for audit in rollup.audits { #expect(screen.spoken.contains(audit.title)) }
    }

    @Test func tryAgainLoadsTheOverview() async throws {
        let screen = HostedScreen(NavigationStack { SecurityScreen(viewModel: RealSecurityViewModel(loadSecurity: Flaky())) })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadSecurity().vulnerabilities.first).title)
    }

    @Test func tryAgainLoadsTheRollup() async throws {
        let screen = HostedScreen(NavigationStack {
            SecurityRollupScreen(viewModel: RealSecurityRollupViewModel(loadSecurityRollup: Flaky()))
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadSecurityRollup().teams.first).team)
    }

    @Test func draggingThePanelShutClearsTheSelection() async throws {
        let vulnerability = try #require(try await component.loadSecurity().vulnerabilities.first)
        let screen = HostedScreen(NavigationStack { assembler.makeSecurityScreen() })
        try await screen.press(vulnerability.title)
        try await screen.waitFor(vulnerability.summary)
        try await screen.dragPanelShut()
        try await screen.waitUntilGone(vulnerability.summary)
        try await screen.waitUntil("nothing is selected") { try !screen.control(vulnerability.title).isSelected }
    }

    @Test func theRollupSaysWhatIsLateOrDueSoon() async throws {
        let rollup = try await component.loadSecurityRollup()
        #expect(Set(rollup.teams.map(\.pastFixTone)).count > 1 && Set(rollup.audits.map(\.tone)).count > 1)
        let screen = HostedScreen(NavigationStack { assembler.makeSecurityRollupScreen() })
        try await screen.waitFor(try #require(rollup.teams.first).team)
        for team in rollup.teams {
            #expect(try screen.row(team.team, columns: 5).suffix(2) == [
                HostedScreen.status(team.pastFixDate.formatted(), team.pastFixTone),
                HostedScreen.status(team.expiringIn30Days.formatted(), team.expiringTone),
            ])
        }
        for audit in rollup.audits {
            #expect(try screen.row(audit.title, columns: 3).last == HostedScreen.status(audit.due.shortDateText, audit.tone))
        }
    }

    @Test func eachTaskSaysWhetherItIsDueSoon() async throws {
        let tasks = try await component.loadSecurity().tasks
        #expect(Set(tasks.map(\.tone)).count > 1)
        let screen = HostedScreen(NavigationStack { assembler.makeSecurityScreen() })
        try await screen.waitFor(try #require(tasks.first).title)
        for task in tasks {
            #expect(try screen.row(task.title, columns: 2) == [HostedScreen.status(task.dueText, task.tone)])
        }
    }
}
