import Foundation
import Testing

@testable import ServiceComponent

private struct FakeRollupRepository: ServiceRollupRepository {
    var fails = false

    func rollup() async throws(ServiceRepositoryError) -> ServiceRollup {
        if fails { throw .unavailable }
        return SampleServiceRollupData.rollup(now: .now)
    }
}

struct LoadServiceRollupTests {
    @Test func carriesFourFiguresTeamsAndIncidents() async throws {
        let rollup = try await LoadServiceRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.figures.map(\.kind) == ServiceRollupFigureKind.allCases)
        #expect(rollup.teams.map(\.team) == ["Data", "Identity", "Mobile", "Payments"])
        #expect(rollup.figures.first { $0.kind == .majorIncidents }?.measure == .count(rollup.incidents.count))
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: ServiceError.unavailable) { try await LoadServiceRollupUseCase(repository: FakeRollupRepository(fails: true))() }
    }
}

struct TeamServiceTests {
    @Test func tonesFollowTheThresholds() {
        let identity = TeamService(team: "Identity", withinSla: 0.93, uptime: 0.9991, errorBudgetLeft: 0.28, outOfHoursPages: 9)
        let data = TeamService(team: "Data", withinSla: 0.97, uptime: 0.9993, errorBudgetLeft: 0.71, outOfHoursPages: 2)
        #expect([identity.slaTone, identity.budgetTone, identity.pagesTone] == [.warn, .warn, .warn])
        #expect([data.slaTone, data.budgetTone, data.pagesTone] == [.neutral, .neutral, .neutral])
    }

    @Test func incidentsWithOpenActionsNeedAttention() {
        let open = TeamIncident(incident: IncidentSummary(id: "i", title: "t", date: .now, severity: 2, actionsOpen: 3), team: "t")
        let closed = TeamIncident(incident: IncidentSummary(id: "j", title: "t", date: .now, severity: 2, actionsOpen: 0), team: "t")
        #expect(open.actionsTone == .warn && closed.actionsTone == .neutral)
    }
}
