import EMCore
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

private struct Fixed: LoadServiceRecord {
    let record: ServiceRecord

    static func record(hasDrivers: Bool, hasEvents: Bool) -> ServiceRecord {
        ServiceRecord(
            id: "s", name: "s", team: "Payments", metrics: [], series: CostSeries(firstDay: .now, costs: [100, 100]),
            drivers: hasDrivers ? [
                CostDriver(id: "steady", resource: "Storage", average: Money(100), yesterday: Money(100)),
                CostDriver(id: "spiked", resource: "Compute", average: Money(100), yesterday: Money(400)),
            ] : [],
            events: hasEvents ? [CostEvent(id: "e", time: .now, text: "Backfill started")] : []
        )
    }

    func callAsFunction(id: String) async throws(FinanceError) -> ServiceRecord { record }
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

    @Test func servicesAndLicencesSayWhichNeedAttention() async throws {
        let overview = try await component.loadFinance()
        #expect(Set(overview.services.map(\.tone)).count > 1 && Set(overview.licences.map(\.tone)).count > 1)
        let screen = HostedScreen(assembler.makeFinanceScreen())
        try await screen.waitFor(try #require(overview.services.first).name)
        for service in overview.services {
            #expect(try screen.row(service.name, columns: 4)[1] == HostedScreen.status(service.yesterday.text, service.tone))
        }
        for licence in overview.licences {
            #expect(try screen.row(licence.product, columns: 3).last == HostedScreen.status(licence.renews.shortDateText, licence.tone))
        }
    }

    @Test func theRollupSaysHowBadEachSpikeIs() async throws {
        let spikes = try await component.loadFinanceRollup().spikes
        let screen = HostedScreen(NavigationStack { assembler.makeFinanceRollupScreen() })
        try await screen.waitFor(try #require(spikes.first).title)
        #expect(try screen.row(spikes[0].title, columns: 4) == ["Payments", "Urgent, +155%", "Urgent, Not yet"])
        #expect(try screen.row(spikes[1].title, columns: 4) == ["Data", "+60%", "Backfill"])
    }

    /// What drove a spike, and what happened around it, show together or not at all.
    @Test(arguments: [(true, false), (false, true), (false, false)])
    func aRecordExplainsASpikeWithWhateverIsKnown(hasDrivers: Bool, hasEvents: Bool) async throws {
        let record = Fixed.record(hasDrivers: hasDrivers, hasEvents: hasEvents)
        let screen = HostedScreen(NavigationStack {
            ServiceRecordScreen(
                viewModel: RealServiceRecordViewModel(id: "s", loadServiceRecord: Fixed(record: record)),
                route: ServiceRoute(id: "s", name: "s")
            )
        })
        try await screen.waitFor(record.series.recordTitle)
        #expect(screen.spoken.contains(String(localized: FinanceStrings.sectionDrivers)) == (hasDrivers || hasEvents))
        if hasDrivers {
            for driver in record.drivers {
                #expect(try screen.row(driver.resource, columns: 3).last == HostedScreen.status(driver.yesterday.text, driver.tone))
            }
        }
        if hasEvents { #expect(screen.spoken.contains("Backfill started")) }
    }
}
