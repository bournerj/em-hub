import EMCore
import Foundation
import Testing

@testable import FinanceComponent

/// 17 December 2026, midday.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

private struct FakeFinanceRepository: FinanceRepository {
    var error: FinanceRepositoryError?

    func overview() async throws(FinanceRepositoryError) -> FinanceOverview {
        if let error { throw error }
        return SampleFinanceData.overview(now: december17)
    }

    func serviceRecord(id: String) async throws(FinanceRepositoryError) -> ServiceRecord {
        if let error { throw error }
        return SampleFinanceData.records(now: december17)[0]
    }
}

struct LoadFinanceTests {
    @Test func returnsTheOverview() async throws {
        let overview = try await LoadFinanceUseCase(repository: FakeFinanceRepository())()
        #expect(overview.metrics.count == FinanceMetricKind.allCases.count)
    }

    @Test(arguments: [
        (FinanceRepositoryError.notFound, FinanceError.notFound),
        (.unavailable, .unavailable),
    ])
    func mapsRepositoryErrors(repositoryError: FinanceRepositoryError, expected: FinanceError) async {
        await #expect(throws: expected) { try await LoadFinanceUseCase(repository: FakeFinanceRepository(error: repositoryError))() }
        await #expect(throws: expected) {
            try await LoadServiceRecordUseCase(repository: FakeFinanceRepository(error: repositoryError))(id: "x")
        }
    }
}

struct CostSeriesTests {
    private let series = CostSeries(firstDay: december17, costs: [100, 100, 100, 100, 200])

    @Test func averageIsOfTheDaysBeforeTheLast() {
        #expect(series.average.amount == 100)
        #expect(series.yesterday.amount == 200)
        #expect(series.monthToDate.amount == 600)
    }

    @Test func aDayTwiceTheAverageIsASpike() {
        #expect(series.spikeDay != nil)
        #expect(series.aboveAverage == 1)
        #expect(CostSeries(firstDay: december17, costs: [100, 100, 110]).spikeDay == nil)
    }

    @Test func forecastCarriesTheAverageToTheEndOfTheMonth() {
        #expect(series.forecast(daysInMonth: 10).amount == 1200)
    }

    @Test func costTones() {
        #expect(costTone(average: 100, actual: 130) == .warn)
        #expect(costTone(average: 100, actual: 200) == .bad)
        #expect(costTone(average: 100, actual: 110) == .neutral)
        #expect(costTone(average: 0, actual: 50) == .neutral)
    }
}

struct SampleFinanceDataTests {
    private let overview = SampleFinanceData.overview(now: december17)

    @Test func figuresAreWorkedOutFromTheDailyCosts() {
        func metric(_ kind: FinanceMetricKind) -> FinanceFigure<FinanceMetricKind> { overview.metrics.first { $0.kind == kind }! }
        #expect(metric(.yesterday).measure == .money(Money(1940)))
        #expect(metric(.monthToDate).measure == .money(Money(21_610)))
        #expect(overview.series.costs.count == 16)
        #expect(metric(.yesterday).tone == .bad)
        #expect(metric(.forecast).tone == .warn)
    }

    @Test func servicesAreLargestFirstAndMatchTheirRecords() {
        let names = overview.services.map(\.name)
        #expect(names == ["payments-api", "checkout-web", "ledger-service"])
        let ledger = SampleFinanceData.records(now: december17).first { $0.id == "ledger-service" }!
        #expect(overview.services.last?.monthToDate == ledger.series.monthToDate)
        #expect(ledger.series.monthToDate.amount == 4190)
        #expect(overview.services.last?.tone == .bad)
    }

    @Test func onlyTheLedgerHasASpikeToExplain() {
        let records = SampleFinanceData.records(now: december17)
        #expect(records.filter { $0.series.spikeDay != nil }.map(\.id) == ["ledger-service"])
        #expect(records.first { $0.id == "ledger-service" }?.drivers.count == 3)
        #expect(records.first { $0.id == "ledger-service" }?.drivers.first?.tone == .bad)
    }

    @Test func aLicenceRenewingSoonNeedsAttention() {
        #expect(overview.licences[0].renewsIn == .seconds(18 * 86400))
        #expect(overview.licences[0].tone == .neutral)
        #expect(Licence(id: "l", product: "p", yearly: Money(1), renews: .now, renewsIn: .seconds(5 * 86400)).tone == .warn)
    }
}

struct SampleServiceRecordTests {
    @Test func openingAServiceGivesThatServiceOrNothing() async throws {
        let repository = SampleFinanceRepository(delay: .zero, now: { .now })
        for service in try await repository.overview().services {
            #expect(try await repository.serviceRecord(id: service.id).id == service.id)
        }
        await #expect(throws: FinanceRepositoryError.notFound) { try await repository.serviceRecord(id: "nope") }
    }
}
