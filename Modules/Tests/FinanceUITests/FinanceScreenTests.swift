import FinanceComponent
import LocalStore
import ScreenTesting
import SwiftUI
import Testing

@testable import FinanceUI

private struct Flaky: LoadFinance, LoadFinanceRollup, LoadServiceRecord {
    let real = FinanceComponentAssembler(source: .sample(delay: .zero))
    let first = FailOnce()

    func callAsFunction() async throws(FinanceError) -> FinanceOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadFinance()
    }

    func callAsFunction() async throws(FinanceError) -> FinanceRollup {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadFinanceRollup()
    }

    func callAsFunction(id: String) async throws(FinanceError) -> ServiceRecord {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadServiceRecord(id: id)
    }
}

/// The screens as they are drawn, with the component's own made-up data.
@MainActor
struct FinanceScreenTests {
    private let component = FinanceComponentAssembler(source: .sample(delay: .zero))
    private var assembler: FinanceUIAssembler { FinanceUIAssembler(financeComponentAssembler: component) }

    @Test func showsServicesLicencesAndReadsOutTheChart() async throws {
        let overview = try await component.loadFinance()
        let screen = HostedScreen(assembler.makeFinanceScreen())
        try await screen.waitFor(try #require(overview.services.first).name)
        for service in overview.services { #expect(screen.spoken.contains(service.name)) }
        for licence in overview.licences { #expect(screen.spoken.contains(licence.product)) }
        #expect(screen.spoken.contains(overview.series.summary))
        #expect(screen.subtitle.contains(overview.month.monthText))
    }

    @Test func theSpendTrendIsReadOutOnceThereIsHistory() async throws {
        let component = FinanceComponentAssembler(source: .local(try LocalDatabase(), delay: .zero))
        let trend = try #require(try await component.loadFinance().trend)
        #expect(trend.months.count > 1)
        let screen = HostedScreen(FinanceUIAssembler(financeComponentAssembler: component).makeFinanceScreen())
        try await screen.waitFor(trend.summary)
    }

    @Test func choosingAServiceOpensItsRecord() async throws {
        for service in try await component.loadFinance().services {
            let record = try await component.loadServiceRecord(id: service.id)
            let screen = HostedScreen(assembler.makeFinanceScreen())
            try await screen.press(service.name)
            try await screen.waitFor(record.series.recordTitle)
            #expect(screen.title == service.name)
            #expect(screen.subtitle.contains(record.team))
            for driver in record.drivers { #expect(screen.spoken.contains(driver.resource)) }
            for event in record.events { #expect(screen.spoken.contains(event.text)) }
        }
    }

    @Test func theRollupShowsEveryTeamAndSpike() async throws {
        let rollup = try await component.loadFinanceRollup()
        let screen = HostedScreen(NavigationStack { assembler.makeFinanceRollupScreen() })
        try await screen.waitFor(try #require(rollup.teams.first).team)
        for team in rollup.teams { #expect(screen.spoken.contains(team.differenceText)) }
        for spike in rollup.spikes { #expect(screen.spoken.contains(spike.explanationText)) }
        #expect(screen.subtitle.contains(rollup.month.monthText))
    }

    @Test func tryAgainLoadsTheOverview() async throws {
        let screen = HostedScreen(NavigationStack {
            FinanceScreen(viewModel: RealFinanceViewModel(loadFinance: Flaky())) { _ in }
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadFinance().services.first).name)
    }

    @Test func tryAgainLoadsTheRollup() async throws {
        let screen = HostedScreen(NavigationStack {
            FinanceRollupScreen(viewModel: RealFinanceRollupViewModel(loadFinanceRollup: Flaky()))
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadFinanceRollup().teams.first).team)
    }

    @Test func tryAgainLoadsTheRecord() async throws {
        let service = try #require(try await component.loadFinance().services.first)
        let screen = HostedScreen(NavigationStack {
            ServiceRecordScreen(
                viewModel: RealServiceRecordViewModel(id: service.id, loadServiceRecord: Flaky()),
                route: ServiceRoute(id: service.id, name: service.name)
            )
        })
        try await screen.press("Try again")
        try await screen.waitFor(try await component.loadServiceRecord(id: service.id).series.recordTitle)
    }

    @Test func aServiceThatIsGoneOffersNoRetry() async throws {
        let screen = HostedScreen(NavigationStack {
            ServiceRecordScreen(
                viewModel: RealServiceRecordViewModel(id: "nope", loadServiceRecord: component.loadServiceRecord),
                route: ServiceRoute(id: "nope", name: "nope")
            )
        })
        try await screen.waitFor(String(localized: FinanceStrings.recordGone))
        #expect(!screen.spoken.contains("Try again"))
    }
}
