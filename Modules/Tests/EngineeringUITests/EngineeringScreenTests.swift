import EMCore
import EngineeringComponent
import ScreenTesting
import SwiftUI
import Testing

@testable import EngineeringUI

private struct Flaky: LoadEngineering, LoadEngineeringRollup, LoadRepository {
    let real = EngineeringComponentAssembler(source: .sample(delay: .zero))
    let first = FailOnce()

    func callAsFunction() async throws(EngineeringError) -> EngineeringOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadEngineering()
    }

    func callAsFunction() async throws(EngineeringError) -> EngineeringRollup {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadEngineeringRollup()
    }

    func callAsFunction(id: String) async throws(EngineeringError) -> RepositoryDetail {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadRepository(id: id)
    }
}

/// One repository in whatever state a test needs.
private struct Fixed: LoadRepository {
    static let health: [HealthFinding] = [.vulnerability("HTTP library", fixIn: .seconds(2 * 86400)), .knownBy(["Aisha K."])]
    let detail: RepositoryDetail

    static func repository(waiting: Duration, flaky: Int, before: Int, passed: Bool) -> RepositoryDetail {
        RepositoryDetail(
            id: "r", name: "r", ownerTeam: "Payments", mainBuild: .passing, openPullRequests: 1, flakyTestCount: flaky,
            flakyTestsBefore: before, deploysPerDay: 1, lastDeploy: .now, highVulnerabilities: 0, vulnerabilityFixIn: nil,
            pullRequests: [PullRequest(id: "p", repository: "r", title: "A pull request", author: "Leo M.", waiting: waiting)],
            recentBuilds: [BuildRun(id: "b", commit: "A commit", passed: passed, finishedAt: .now)], flakyTests: [], health: health
        )
    }

    func callAsFunction(id: String) async throws(EngineeringError) -> RepositoryDetail { detail }
}

/// The screens as they are drawn, with the component's own made-up data.
@MainActor
struct EngineeringScreenTests {
    private let component = EngineeringComponentAssembler(source: .sample(delay: .zero))
    private var assembler: EngineeringUIAssembler { EngineeringUIAssembler(engineeringComponentAssembler: component) }

    @Test func showsEveryRepositoryReviewEngineerAndTool() async throws {
        let overview = try await component.loadEngineering()
        let screen = HostedScreen(assembler.makeEngineeringScreen())
        try await screen.waitFor(try #require(overview.repositories.first).name)
        for repository in overview.repositories { #expect(screen.spoken.contains(repository.name)) }
        for request in overview.reviewQueue { #expect(screen.spoken.contains(request.title)) }
        for engineer in overview.engineers { #expect(screen.spoken.contains("@\(engineer.githubHandle)")) }
        for item in overview.tooling { #expect(screen.spoken.contains(item.status.text)) }
        #expect(screen.title == "Engineering")
    }

    @Test func choosingARepositoryOpensItsDetail() async throws {
        for repository in try await component.loadEngineering().repositories {
            let detail = try await component.loadRepository(id: repository.id)
            let screen = HostedScreen(assembler.makeEngineeringScreen())
            try await screen.press(repository.name)
            try await screen.waitFor(try #require(detail.recentBuilds.first).commit)
            #expect(screen.title == repository.name)
            #expect(screen.subtitle.contains(detail.ownerTeam))
            for request in detail.pullRequests { #expect(screen.spoken.contains(request.title)) }
            for test in detail.flakyTests { #expect(screen.spoken.contains(test.name)) }
            for finding in detail.health { #expect(screen.spoken.contains(finding.status)) }
        }
    }

    @Test func theRollupShowsEveryTeamAndItsTechDebt() async throws {
        let rollup = try await component.loadEngineeringRollup()
        let screen = HostedScreen(NavigationStack { assembler.makeEngineeringRollupScreen() })
        try await screen.waitFor(try #require(rollup.techDebt.first).title)
        for team in rollup.teams {
            #expect(screen.spoken.contains(team.team))
            for metric in team.metrics { #expect(screen.spoken.contains(metric.text)) }
        }
    }

    @Test func tryAgainLoadsTheOverview() async throws {
        let screen = HostedScreen(NavigationStack {
            EngineeringScreen(viewModel: RealEngineeringViewModel(loadEngineering: Flaky())) { _ in }
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadEngineering().repositories.first).name)
    }

    @Test func tryAgainLoadsTheRollup() async throws {
        let screen = HostedScreen(NavigationStack {
            EngineeringRollupScreen(viewModel: RealEngineeringRollupViewModel(loadEngineeringRollup: Flaky()))
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadEngineeringRollup().teams.first).team)
    }

    @Test func tryAgainLoadsTheRepository() async throws {
        let repository = try #require(try await component.loadEngineering().repositories.first)
        let screen = HostedScreen(NavigationStack {
            RepositoryScreen(
                viewModel: RealRepositoryViewModel(id: repository.id, loadRepository: Flaky()),
                route: RepositoryRoute(id: repository.id, name: repository.name)
            )
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadRepository(id: repository.id).recentBuilds.first).commit)
    }

    @Test func aRepositoryThatIsGoneOffersNoRetry() async throws {
        let screen = HostedScreen(NavigationStack {
            RepositoryScreen(
                viewModel: RealRepositoryViewModel(id: "nope", loadRepository: component.loadRepository),
                route: RepositoryRoute(id: "nope", name: "nope")
            )
        })
        try await screen.waitFor(String(localized: EngineeringStrings.repositoryGone))
        #expect(!screen.spoken.contains("Try again"))
    }

    @Test func theRollupSaysWhichFiguresNeedAttention() async throws {
        let teams = try await component.loadEngineeringRollup().teams
        #expect(teams.flatMap(\.metrics).contains { $0.tone != .neutral })
        let screen = HostedScreen(NavigationStack { assembler.makeEngineeringRollupScreen() })
        try await screen.waitFor(try #require(teams.first).team)
        for team in teams {
            #expect(try screen.row(team.team, columns: 6) == team.metrics.map { HostedScreen.status($0.text, $0.tone) })
        }
    }

    private func screen(of repository: RepositoryDetail) async throws -> HostedScreen {
        let screen = HostedScreen(NavigationStack {
            RepositoryScreen(
                viewModel: RealRepositoryViewModel(id: repository.id, loadRepository: Fixed(detail: repository)),
                route: RepositoryRoute(id: repository.id, name: repository.name)
            )
        })
        try await screen.waitFor(String(localized: EngineeringStrings.statFlakyTests))
        return screen
    }

    @Test func aRepositoryInTroubleSaysWhy() async throws {
        let repository = Fixed.repository(waiting: .seconds(3 * 86400), flaky: 11, before: 6, passed: false)
        let screen = try await screen(of: repository)
        #expect(screen.spoken.contains(HostedScreen.status(String(localized: EngineeringStrings.noteWaitingOverTarget(1)), .warn)))
        #expect(screen.spoken.contains(HostedScreen.status(String(localized: EngineeringStrings.noteFlakyUpFrom(6)), .warn)))
        #expect(try screen.row("A pull request", columns: 3).last == HostedScreen.status("3 days", .warn))
        #expect(try screen.row("A commit", columns: 3).first == HostedScreen.status(String(localized: EngineeringStrings.buildFailed), .bad))
    }

    @Test func aHealthyRepositoryHasNothingToAdd() async throws {
        let repository = Fixed.repository(waiting: .seconds(4 * 3600), flaky: 2, before: 2, passed: true)
        let screen = try await screen(of: repository)
        for stat in ["\(String(localized: EngineeringStrings.statOpenPullRequests)), 1", "\(String(localized: EngineeringStrings.statFlakyTests)), 2"] {
            #expect(screen.spoken.components(separatedBy: "\n").contains(stat))
        }
        #expect(try screen.row("A pull request", columns: 3).last == "4 hours")
        #expect(try screen.row("A commit", columns: 3).first == HostedScreen.status(String(localized: EngineeringStrings.buildPassed), .good))
    }

    @Test func healthFindingsSayWhichNeedAttention() async throws {
        let screen = try await screen(of: Fixed.repository(waiting: .zero, flaky: 0, before: 0, passed: true))
        for finding in Fixed.health {
            #expect(try screen.row(finding.item, columns: 2) == [HostedScreen.status(finding.status, finding.tone)])
        }
    }
}
