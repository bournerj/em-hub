import LocalStore
import Testing

@testable import ServiceComponent

/// The app only ever builds this component through its assembler, so these check
/// that the team and the database it is given are the ones used.
struct ServiceAssemblerWiringTests {
    private func scopes(_ database: LocalDatabase) async throws -> [String] {
        try await MeasurementStore(database: database).scopes(metric: "downtime.minutes")
    }

    private func assembler(_ database: LocalDatabase, team: String?) -> ServiceComponentAssembler {
        ServiceComponentAssembler(source: .local(database, delay: .zero), team: team)
    }

    /// What a team's history is made up as, to compare with what was loaded.
    private func madeUp(team: String) async throws -> UptimeHistory {
        let store = UptimeStore(database: try LocalDatabase())
        try await store.ingest(team: team, now: .now)
        return try await store.history(team: team, now: .now)
    }

    @Test func aManagersServiceReadsOnlyTheirTeamsFigures() async throws {
        let database = try LocalDatabase()
        let overview = try await assembler(database, team: "Mobile").loadService()
        #expect(try await scopes(database) == ["team:Mobile"])
        #expect(try await overview.uptimeHistory == madeUp(team: "Mobile"))
    }

    @Test func withNoTeamItReadsTheWholeWebsitesFigures() async throws {
        let database = try LocalDatabase()
        _ = try await assembler(database, team: nil).loadService()
        #expect(try await scopes(database) == ["web"])
    }

    @Test func theRollupReadsEveryTeamFromTheSameDatabase() async throws {
        let database = try LocalDatabase()
        _ = try await assembler(database, team: nil).loadServiceRollup()
        #expect(try await scopes(database) == ["team:Data", "team:Identity", "team:Mobile", "team:Payments"])
    }

    @Test func sampleDataAlsoFollowsTheTeam() async throws {
        let overview = try await ServiceComponentAssembler(source: .sample(delay: .zero), team: "Mobile").loadService()
        #expect(try await overview.uptimeHistory == madeUp(team: "Mobile"))
    }
}
