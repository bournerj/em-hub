import EMCore
import Foundation
import Testing

@testable import EngineeringComponent

/// A repository whose answers each test sets up.
private struct FakeEngineeringRepository: EngineeringRepository {
    var error: EngineeringRepositoryError?

    func overview() async throws(EngineeringRepositoryError) -> EngineeringOverview {
        if let error { throw error }
        return SampleEngineeringData.overview(now: .now)
    }

    func repository(id: String) async throws(EngineeringRepositoryError) -> RepositoryDetail {
        if let error { throw error }
        return SampleEngineeringData.repositories(now: .now)[0]
    }
}

struct LoadEngineeringTests {
    @Test func returnsTheOverview() async throws {
        let overview = try await LoadEngineeringUseCase(repository: FakeEngineeringRepository())()
        #expect(overview.metrics.count == MetricKind.allCases.count)
    }

    @Test(arguments: [
        (EngineeringRepositoryError.notFound, EngineeringError.notFound),
        (.unavailable, .unavailable),
    ])
    func mapsRepositoryErrors(repositoryError: EngineeringRepositoryError, expected: EngineeringError) async {
        let useCase = LoadEngineeringUseCase(repository: FakeEngineeringRepository(error: repositoryError))
        await #expect(throws: expected) { try await useCase() }
    }
}

struct LoadRepositoryTests {
    @Test func mapsRepositoryErrors() async {
        let useCase = LoadRepositoryUseCase(repository: FakeEngineeringRepository(error: .notFound))
        await #expect(throws: EngineeringError.notFound) { try await useCase(id: "x") }
    }
}

struct PullRequestTests {
    @Test func aReviewIsOverTargetAfterFortyEightHours() {
        func request(_ waiting: Duration) -> PullRequest {
            PullRequest(id: "1", repository: "r", title: "t", author: "a", waiting: waiting)
        }
        #expect(request(.hours(47)).isOverTarget == false)
        #expect(request(.hours(48)).isOverTarget)
        #expect(request(.days(3)).isOverTarget)
    }

    @Test func countsTheRequestsOverTargetInARepository() {
        let checkout = SampleEngineeringData.repositories(now: .now).first { $0.id == "checkout-web" }
        #expect(checkout?.pullRequestsOverTarget == 2)
    }
}

struct SampleEngineeringRepositoryTests {
    private let repository = SampleEngineeringRepository(delay: .zero, now: { Date(timeIntervalSince1970: 1_800_000_000) })

    @Test func everyRepositoryInTheOverviewCanBeOpened() async throws {
        let overview = try await repository.overview()
        for summary in overview.repositories {
            let detail = try await repository.repository(id: summary.id)
            #expect(detail.name == summary.name)
            #expect(detail.openPullRequests == summary.openPullRequests)
        }
    }

    @Test func anUnknownRepositoryIsNotFound() async {
        await #expect(throws: EngineeringRepositoryError.notFound) {
            try await repository.repository(id: "missing")
        }
    }
}

struct FlakyToneTests {
    @Test func manyFlakyTestsNeedAttention() {
        let overview = SampleEngineeringData.overview(now: .now)
        func tone(_ id: String) -> Tone? { overview.repositories.first { $0.id == id }?.flakyTone }
        #expect(tone("checkout-web") == .warn)
        #expect(tone("payments-api") == .neutral)
    }
}
