import Foundation
import LocalStore
import Testing

@testable import ServiceComponent

private struct FakeServiceRepository: ServiceRepository {
    var error: ServiceRepositoryError?

    func overview() async throws(ServiceRepositoryError) -> ServiceOverview {
        if let error { throw error }
        return SampleServiceData.overview(now: .now)
    }

    func incident(id: String) async throws(ServiceRepositoryError) -> IncidentDetail {
        if let error { throw error }
        return SampleServiceData.incidents(now: .now)[0]
    }
}

struct LoadServiceTests {
    @Test func returnsTheOverview() async throws {
        let overview = try await LoadServiceUseCase(repository: FakeServiceRepository())()
        #expect(overview.metrics.count == ServiceMetricKind.allCases.count)
    }

    @Test(arguments: [
        (ServiceRepositoryError.notFound, ServiceError.notFound),
        (.unavailable, .unavailable),
    ])
    func mapsRepositoryErrors(repositoryError: ServiceRepositoryError, expected: ServiceError) async {
        let useCase = LoadServiceUseCase(repository: FakeServiceRepository(error: repositoryError))
        await #expect(throws: expected) { try await useCase() }
    }

    @Test func incidentErrorsAreMappedToo() async {
        let useCase = LoadIncidentUseCase(repository: FakeServiceRepository(error: .notFound))
        await #expect(throws: ServiceError.notFound) { try await useCase(id: "x") }
    }
}

struct SupportTicketTests {
    private func ticket(slaLeft: Duration) -> SupportTicket {
        SupportTicket(
            id: "1", key: "K-1", title: "t", summary: "s", priority: 2, owner: .unassigned, service: "svc",
            raised: .now, resolveBy: .now, slaLeft: slaLeft, activity: []
        )
    }

    @Test func aTicketIsUrgentUnderFourHoursAndNeedsAttentionUnderADay() {
        #expect(ticket(slaLeft: .seconds(3 * 3600)).slaTone == .bad)
        #expect(ticket(slaLeft: .seconds(7 * 3600)).slaTone == .warn)
        #expect(ticket(slaLeft: .seconds(2 * 86400)).slaTone == .neutral)
    }

    @Test func theOverviewListsTheTicketsClosestToBreachFirst() {
        let left = SampleServiceData.overview(now: .now).tickets.map(\.slaLeft)
        #expect(left == left.sorted())
    }
}

struct IncidentDetailTests {
    @Test func countsOpenAndPastDueActions() {
        let incident = SampleServiceData.incidents(now: Date(timeIntervalSince1970: 1_800_000_000))[0]
        #expect(incident.actionsOpen == 2)
        #expect(incident.actionsPastDue >= 0 && incident.actionsPastDue <= incident.actionsOpen)
    }

    @Test func aFollowUpDueInThePastIsPastDue() {
        func day(_ month: Int, _ day: Int) -> Date {
            Calendar.current.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
        }
        // The follow-ups fall due on 10 and 30 December.
        #expect(SampleServiceData.incidents(now: day(12, 31))[0].actionsPastDue == 2)
        #expect(SampleServiceData.incidents(now: day(12, 15))[0].actionsPastDue == 1)
        #expect(SampleServiceData.incidents(now: day(12, 5))[0].actionsPastDue == 0)
    }

    @Test func durationIsTheTimeBetweenStartAndEnd() {
        let incident = SampleServiceData.incidents(now: .now)[0]
        #expect(incident.duration == .seconds(47 * 60))
    }
}

struct LocalServiceRepositoryBasicsTests {
    private let repository = LocalServiceRepository(database: try! LocalDatabase(), team: nil, delay: .zero)

    @Test func everyIncidentInTheOverviewCanBeOpened() async throws {
        let overview = try await repository.overview()
        for summary in overview.incidents {
            let detail = try await repository.incident(id: summary.id)
            #expect(detail.title == summary.title)
            #expect(detail.actionsOpen == summary.actionsOpen)
        }
    }

    @Test func anUnknownIncidentIsNotFound() async {
        await #expect(throws: ServiceRepositoryError.notFound) { try await repository.incident(id: "missing") }
    }
}
