import LocalStore
import Testing

@testable import DeliveryComponent

/// The app only ever builds this component through its assembler, so these check
/// that the team and the database it is given are the ones used.
struct DeliveryAssemblerWiringTests {
    private func scopes(_ database: LocalDatabase) async throws -> [String] {
        try await MeasurementStore(database: database).scopes(metric: "lead_time.median_days")
    }

    private func assembler(_ database: LocalDatabase, team: String?) -> DeliveryComponentAssembler {
        DeliveryComponentAssembler(source: .local(database, delay: .zero), team: team)
    }

    @Test func aManagersDeliveryReadsOnlyTheirTeamsFigures() async throws {
        let database = try LocalDatabase()
        let overview = try await assembler(database, team: "Mobile").loadDelivery()
        #expect(try await scopes(database) == ["team:Mobile"])
        #expect(overview.leadTime == SampleDeliveryData.leadTimeHistory(now: .now, team: "Mobile"))
    }

    @Test func withNoTeamItReadsEveryonesFigures() async throws {
        let database = try LocalDatabase()
        _ = try await assembler(database, team: nil).loadDelivery()
        #expect(try await scopes(database) == ["all"])
    }

    @Test func theRollupReadsEveryTeamFromTheSameDatabase() async throws {
        let database = try LocalDatabase()
        let rollup = try await assembler(database, team: nil).loadDeliveryRollup()
        #expect(try await scopes(database) == ["team:Data", "team:Identity", "team:Mobile", "team:Payments"])
        #expect(rollup.leadTimes.map(\.team) == ["Data", "Identity", "Mobile", "Payments"])
    }

    @Test func sampleDataAlsoFollowsTheTeam() async throws {
        let overview = try await DeliveryComponentAssembler(source: .sample(delay: .zero), team: "Mobile").loadDelivery()
        #expect(overview.leadTime == SampleDeliveryData.leadTimeHistory(now: .now, team: "Mobile"))
    }
}
