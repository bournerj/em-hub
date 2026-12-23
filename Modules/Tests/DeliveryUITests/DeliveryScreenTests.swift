import EMCore
import DeliveryComponent
import LocalStore
import ScreenTesting
import SwiftUI
import Testing

@testable import DeliveryUI

private struct Flaky: LoadDelivery, LoadDeliveryRollup {
    let real = DeliveryComponentAssembler(source: .sample(delay: .zero))
    let first = FailOnce()

    func callAsFunction() async throws(DeliveryError) -> DeliveryOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadDelivery()
    }

    func callAsFunction() async throws(DeliveryError) -> DeliveryRollup {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadDeliveryRollup()
    }
}

/// Lead time that has doubled over the last four weeks.
private struct SlowerTeam: LoadDeliveryRollup {
    static let team = TeamLeadTime(team: "Payments", history: LeadTimeHistory(firstWeek: .now, medianDays: [4, 4, 4, 4, 8, 8, 8, 8]))

    func callAsFunction() async throws(DeliveryError) -> DeliveryRollup {
        DeliveryRollup(start: .now, end: .now.addingTimeInterval(90 * 86400), lanes: [], dependencies: [], leadTimes: [Self.team])
    }
}

/// The screens as they are drawn, with the component's own made-up data.
@MainActor
struct DeliveryScreenTests {
    private let component = DeliveryComponentAssembler(source: .sample(delay: .zero), team: "Payments")
    private var assembler: DeliveryUIAssembler { DeliveryUIAssembler(deliveryComponentAssembler: component) }

    @Test func showsTheBoardMilestonesAndDependencies() async throws {
        let overview = try await component.loadDelivery()
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryScreen {} })
        try await screen.waitFor(try #require(overview.items.first).cardText)
        for item in overview.items { #expect(screen.spoken.contains(item.cardText)) }
        for milestone in overview.milestones { #expect(screen.spoken.contains(milestone.name)) }
        for dependency in overview.dependencies { #expect(screen.spoken.contains(dependency.work)) }
        #expect(screen.spoken.contains(try #require(overview.leadTime).summary))
        #expect(screen.subtitle == overview.sprint.subtitle)
    }

    @Test func choosingACardOpensItsPanelAndCloseShutsIt() async throws {
        let item = try #require(try await component.loadDelivery().items.first { !$0.summary.isEmpty && !$0.history.isEmpty })
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryScreen {} })
        try await screen.press(item.cardText)
        try await screen.waitFor(item.summary)
        #expect(try screen.control(item.cardText).isSelected)
        for event in item.history { #expect(screen.spoken.contains(event.line)) }
        try await screen.press("Close panel")
        try await screen.waitUntilGone(item.summary)
    }

    @Test func anActionCanBeAddedFromAPieceOfWork() async throws {
        let item = try #require(try await component.loadDelivery().items.first)
        var asked = 0
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryScreen { asked += 1 } })
        try await screen.press(item.cardText)
        try await screen.press("Add action")
        #expect(asked == 1)
    }

    @Test func theRollupReadsOutEachTeamsRoadmap() async throws {
        // Lead time by team comes from the database, as it does in the app.
        let component = DeliveryComponentAssembler(source: .local(try LocalDatabase(), delay: .zero))
        let assembler = DeliveryUIAssembler(deliveryComponentAssembler: component)
        let rollup = try await component.loadDeliveryRollup()
        #expect(!rollup.leadTimes.isEmpty)
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryRollupScreen() })
        try await screen.waitFor(try #require(rollup.dependencies.first).work)
        for bar in rollup.lanes.flatMap(\.bars) { #expect(screen.spoken.contains(bar.spokenText)) }
        for dependency in rollup.dependencies { #expect(screen.spoken.contains(dependency.waitingOn)) }
        for team in rollup.leadTimes { #expect(screen.spoken.contains(team.trendText)) }
    }

    @Test func tryAgainLoadsTheSprint() async throws {
        let screen = HostedScreen(NavigationStack { DeliveryScreen(viewModel: RealDeliveryViewModel(loadDelivery: Flaky())) {} })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadDelivery().items.first).cardText)
    }

    @Test func tryAgainLoadsTheRollup() async throws {
        let screen = HostedScreen(NavigationStack {
            DeliveryRollupScreen(viewModel: RealDeliveryRollupViewModel(loadDeliveryRollup: Flaky()))
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadDeliveryRollup().dependencies.first).work)
    }

    @Test func draggingThePanelShutClearsTheSelection() async throws {
        let item = try #require(try await component.loadDelivery().items.first { !$0.summary.isEmpty })
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryScreen {} })
        try await screen.press(item.cardText)
        try await screen.waitFor(item.summary)
        try await screen.dragPanelShut()
        try await screen.waitUntilGone(item.summary)
        try await screen.waitUntil("nothing is selected") { try !screen.control(item.cardText).isSelected }
    }

    @Test func aTeamThatHasSlowedIsMarked() async throws {
        #expect(SlowerTeam.team.tone == .warn)
        let screen = HostedScreen(NavigationStack {
            DeliveryRollupScreen(viewModel: RealDeliveryRollupViewModel(loadDeliveryRollup: SlowerTeam()))
        })
        try await screen.waitFor(HostedScreen.status(SlowerTeam.team.trendText, .warn))
    }

    @Test func blockedCardsAreUrgentAndSoIsTheirPanel() async throws {
        let items = try await component.loadDelivery().items
        let blocked = try #require(items.first { $0.isBlocked })
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryScreen {} })
        try await screen.waitFor(blocked.cardText)
        for item in items {
            #expect(try screen.control(item.cardText).label == HostedScreen.status(item.cardText, item.isBlocked ? .bad : .neutral))
        }
        try await screen.press(blocked.cardText)
        try await screen.waitFor(HostedScreen.status(blocked.eyebrow, .bad))
    }

    @Test func thePanelOfWorkThatIsNotBlockedIsNotUrgent() async throws {
        let item = try #require(try await component.loadDelivery().items.first { !$0.isBlocked && !$0.summary.isEmpty })
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryScreen {} })
        try await screen.press(item.cardText)
        try await screen.waitFor(item.summary)
        #expect(screen.elements.contains { $0.label == item.eyebrow || $0.value == item.eyebrow })
    }

    @Test func eachMilestoneSaysHowItsForecastLooks() async throws {
        let milestones = try await component.loadDelivery().milestones
        #expect(milestones.contains { $0.forecastTone != .neutral })
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryScreen {} })
        try await screen.waitFor(try #require(milestones.first).name)
        for milestone in milestones {
            let forecast = try screen.row(milestone.name, columns: 3).last
            #expect(forecast == HostedScreen.status(milestone.forecast.shortDateText, milestone.forecastTone))
        }
    }

    @Test func eachCrossTeamDependencySaysHowUrgentItIs() async throws {
        let dependencies = try await component.loadDeliveryRollup().dependencies
        #expect(dependencies.contains { $0.tone != .neutral })
        let screen = HostedScreen(NavigationStack { assembler.makeDeliveryRollupScreen() })
        try await screen.waitFor(try #require(dependencies.first).work)
        for dependency in dependencies {
            #expect(try screen.row(dependency.work, columns: 4).last == HostedScreen.status(dependency.age.waitText, dependency.tone))
        }
    }
}
