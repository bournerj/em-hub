import EMCore
import Foundation
import Testing

@testable import DeliveryComponent

private struct FakeDeliveryRepository: DeliveryRepository {
    var fails = false

    func overview() async throws(DeliveryRepositoryError) -> DeliveryOverview {
        if fails { throw .unavailable }
        return SampleDeliveryData.overview(now: december17)
    }
}

/// 17 December 2026, midday.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

struct LoadDeliveryTests {
    @Test func returnsTheOverview() async throws {
        let overview = try await LoadDeliveryUseCase(repository: FakeDeliveryRepository())()
        #expect(overview.metrics.count == DeliveryMetricKind.allCases.count)
    }

    @Test func mapsRepositoryErrors() async {
        let useCase = LoadDeliveryUseCase(repository: FakeDeliveryRepository(fails: true))
        await #expect(throws: DeliveryError.unavailable) { try await useCase() }
    }
}

struct SampleDeliveryDataTests {
    private let overview = SampleDeliveryData.overview(now: december17)
    private func metric(_ kind: DeliveryMetricKind) -> DeliveryMetric { overview.metrics.first { $0.kind == kind }! }

    @Test func progressIsWorkedOutFromThePoints() {
        #expect(metric(.sprintProgress).note == .pointsDone(done: 21, total: 31))
        guard case .percent(let value) = metric(.sprintProgress).measure else { Issue.record("not a percentage"); return }
        #expect(abs(value - 21.0 / 31.0) < 0.0001)
    }

    @Test func blockedWorkIsCountedAndNamed() {
        #expect(metric(.blocked).measure == .count(1))
        #expect(metric(.blocked).note == .blockedItem(key: "PAY-482", age: .seconds(4 * 86400)))
        #expect(metric(.blocked).tone == .bad)
    }

    @Test func everyItemIsInOneColumn() {
        let total = WorkStatus.allCases.map { overview.items(in: $0).count }.reduce(0, +)
        #expect(total == overview.items.count)
        #expect(overview.items(in: .done).count == 3)
    }

    @Test func milestonesFallOnTheNextOccurrenceOfTheirDate() {
        let calendar = Calendar.current
        let checkout = overview.milestones[0]
        #expect(calendar.component(.year, from: checkout.target) == 2027)
        #expect(calendar.component(.month, from: checkout.target) == 1)
        #expect(checkout.targetIn == .seconds(20 * 86400))
    }
}

struct MilestoneTests {
    private func milestone(slipDays: Int, targetInDays: Int) -> Milestone {
        let target = Date(timeIntervalSince1970: 1_800_000_000)
        return Milestone(
            id: "m", name: "n", target: target, forecast: target.addingTimeInterval(Double(slipDays) * 86400),
            targetIn: .seconds(targetInDays * 86400)
        )
    }

    @Test func onTimeAndSoonIsGood() { #expect(milestone(slipDays: 0, targetInDays: 20).forecastTone == .good) }
    @Test func onTimeAndFarOffIsNeutral() { #expect(milestone(slipDays: 0, targetInDays: 100).forecastTone == .neutral) }
    @Test func aShortSlipNeedsAttention() { #expect(milestone(slipDays: 14, targetInDays: 40).forecastTone == .warn) }
    @Test func aMonthLateIsUrgent() { #expect(milestone(slipDays: 35, targetInDays: 40).forecastTone == .bad) }
}

struct DependencyTests {
    @Test func threeDaysOrMoreIsUrgent() {
        #expect(Dependency(id: "a", key: nil, title: "t", waitingOn: "w", age: .seconds(4 * 86400)).tone == .bad)
        #expect(Dependency(id: "a", key: nil, title: "t", waitingOn: "w", age: .seconds(2 * 86400)).tone == .warn)
    }
}

struct DeliveryFigureTests {
    private func metrics(items: [WorkItem] = [], release: Milestone? = nil) -> [DeliveryMetricKind: DeliveryMetric] {
        let leadTime = LeadTimeHistory(firstWeek: december17, medianDays: [])
        let metrics = SampleDeliveryData.metrics(items: items, release: release, leadTime: leadTime, now: december17)
        return Dictionary(uniqueKeysWithValues: metrics.map { ($0.kind, $0) })
    }

    private func release(slipDays: Int) -> Milestone {
        Milestone(
            id: "m", name: "Checkout", target: december17, forecast: december17.addingTimeInterval(Double(slipDays) * 86400),
            targetIn: .seconds(20 * 86400)
        )
    }

    @Test func aSprintWithNoPointsIsNotStarted() {
        #expect(metrics()[.sprintProgress]?.measure == .percent(0))
        #expect(metrics()[.blocked]?.tone == .good)
    }

    @Test func aReleaseIsAtRiskOnlyOnceItSlips() {
        let late = metrics(release: release(slipDays: 5))[.nextRelease]
        #expect(late?.note == .release(name: "Checkout", status: .atRisk) && late?.tone == .warn)
        let onTime = metrics(release: release(slipDays: 0))[.nextRelease]
        #expect(onTime?.note == .release(name: "Checkout", status: .onTrack) && onTime?.tone == .good)
        #expect(metrics()[.nextRelease]?.tone == .neutral)
    }

    @Test func noWeeksOfLeadTimeHaveNoAverage() {
        #expect(LeadTimeHistory(firstWeek: december17, medianDays: []).recent == nil)
    }
}
