import EMCore
import Foundation

extension Duration {
    static func hours(_ hours: Int) -> Duration { .seconds(hours * 3600) }
    static func days(_ days: Int) -> Duration { .seconds(days * 86400) }
}

enum SampleEngineeringData {
    private static func time(_ hour: Int, _ minute: Int, daysAgo: Int = 0, now: Date) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    static func overview(now: Date) -> EngineeringOverview {
        let repositories = repositories(now: now)
        return EngineeringOverview(
            metrics: [
                .init(kind: .diffsPerEngineer, measure: .perWeek(3.4), note: .raisedFrom(.perWeek(3.1)), tone: .good),
                .init(kind: .leadTime, measure: .days(1.8), note: .loweredFrom(.days(2.3)), tone: .good),
                .init(kind: .deploymentFrequency, measure: .perDay(4.2), note: .levelWithLastMonth, tone: .neutral),
                .init(kind: .changeFailureRate, measure: .percent(0.09), note: .raisedFrom(.percent(0.06)), tone: .warn),
                .init(kind: .recoveryTime, measure: .minutes(42), note: .loweredFrom(.minutes(55)), tone: .good),
                .init(kind: .dxiSurvey, measure: .score(71), note: .raisedSince(points: 3, quarter: 3), tone: .good),
                .init(kind: .newCapabilityWork, measure: .percent(0.58), note: .target(.percent(0.60)), tone: .neutral),
            ],
            repositoryCount: 14,
            repositories: repositories.map { detail in
                RepositorySummary(
                    id: detail.id, name: detail.name, openPullRequests: detail.openPullRequests,
                    mainBuild: detail.mainBuild, flakyTests: detail.flakyTestCount,
                    flakyTone: detail.flakyTestCount > 5 ? .warn : .neutral
                )
            },
            reviewQueue: [
                PullRequest(id: "co-1", repository: "checkout-web", title: "Retry on 3DS timeout", author: "Leo M.", waiting: .days(3)),
                PullRequest(id: "co-2", repository: "checkout-web", title: "New address form", author: "Priya N.", waiting: .days(2)),
                PullRequest(id: "pa-1", repository: "payments-api", title: "Partial tax refunds", author: "Aisha K.", waiting: .hours(4)),
            ],
            engineers: [
                Engineer(id: "aisha", name: "Aisha Khan", githubHandle: "aishak", focus: "Payments API"),
                Engineer(id: "leo", name: "Leo Martin", githubHandle: "leom", focus: "Checkout web"),
                Engineer(id: "priya", name: "Priya Nair", githubHandle: "priyan", focus: "Checkout web"),
                Engineer(id: "tom", name: "Tom Baker", githubHandle: "tombk", focus: "Platform"),
            ],
            tooling: [
                ToolingItem(id: "node", subject: .runtime("Node 22", on: "checkout-web"), status: .upgradeBy(time(0, 0, daysAgo: -120, now: now))),
                ToolingItem(id: "pg", subject: .runtime("Postgres 14", on: "ledger-service"), status: .endOfLifeSoon),
                ToolingItem(id: "ai", subject: .aiAssistantWeeklyActive, status: .adoption(7, of: 8)),
            ]
        )
    }

    static func repositories(now: Date) -> [RepositoryDetail] {
        [
            RepositoryDetail(
                id: "payments-api", name: "payments-api", ownerTeam: "Payments", mainBuild: .passing,
                openPullRequests: 6, flakyTestCount: 2, flakyTestsBefore: 2, deploysPerDay: 2.1,
                lastDeploy: time(14, 20, daysAgo: 1, now: now), highVulnerabilities: 0, vulnerabilityFixIn: nil,
                pullRequests: [
                    PullRequest(id: "pa-1", repository: "payments-api", title: "Partial tax refunds", author: "Aisha K.", waiting: .hours(4)),
                ],
                recentBuilds: [
                    BuildRun(id: "pa-b1", commit: "Round refund totals", passed: true, finishedAt: time(10, 5, now: now)),
                    BuildRun(id: "pa-b2", commit: "Add refund reason", passed: true, finishedAt: time(15, 30, daysAgo: 1, now: now)),
                ],
                flakyTests: [FlakyTest(id: "pa-f1", name: "refunds / rounding", failed: 4, runs: 50)],
                health: [.knownBy(["Aisha K.", "Tom B."])]
            ),
            RepositoryDetail(
                id: "checkout-web", name: "checkout-web", ownerTeam: "Payments",
                mainBuild: .failing(since: time(8, 40, now: now)),
                openPullRequests: 9, flakyTestCount: 11, flakyTestsBefore: 6, deploysPerDay: 1.8,
                lastDeploy: time(16, 5, daysAgo: 1, now: now), highVulnerabilities: 1, vulnerabilityFixIn: .days(2),
                pullRequests: [
                    PullRequest(id: "co-1", repository: "checkout-web", title: "Retry on 3DS timeout", author: "Leo M.", waiting: .days(3)),
                    PullRequest(id: "co-2", repository: "checkout-web", title: "New address form", author: "Priya N.", waiting: .days(2)),
                    PullRequest(id: "co-3", repository: "checkout-web", title: "Upgrade form library", author: "Tom B.", waiting: .days(1)),
                    PullRequest(id: "co-4", repository: "checkout-web", title: "Fix wallet button focus", author: "Priya N.", waiting: .hours(3)),
                ],
                recentBuilds: [
                    BuildRun(id: "co-b1", commit: "Bump analytics client", passed: false, finishedAt: time(8, 40, now: now)),
                    BuildRun(id: "co-b2", commit: "Receipt link copy", passed: true, finishedAt: time(16, 0, daysAgo: 1, now: now)),
                    BuildRun(id: "co-b3", commit: "Wallet button spacing", passed: true, finishedAt: time(11, 15, daysAgo: 1, now: now)),
                ],
                flakyTests: [
                    FlakyTest(id: "co-f1", name: "checkout / 3DS redirect returns", failed: 14, runs: 50),
                    FlakyTest(id: "co-f2", name: "address / postcode lookup", failed: 9, runs: 50),
                    FlakyTest(id: "co-f3", name: "wallet / button renders", failed: 6, runs: 50),
                ],
                health: [
                    .runtimeUpgrade("Node 22", by: time(0, 0, daysAgo: -120, now: now)),
                    .vulnerability("Prototype pollution in form package", fixIn: .days(2)),
                    .knownBy(["Leo M.", "Priya N."]),
                ]
            ),
            RepositoryDetail(
                id: "ledger-service", name: "ledger-service", ownerTeam: "Payments", mainBuild: .passing,
                openPullRequests: 1, flakyTestCount: 0, flakyTestsBefore: 0, deploysPerDay: 0.6,
                lastDeploy: time(9, 45, daysAgo: 2, now: now), highVulnerabilities: 0, vulnerabilityFixIn: nil,
                pullRequests: [
                    PullRequest(id: "le-1", repository: "ledger-service", title: "Archive closed periods", author: "Tom B.", waiting: .hours(20)),
                ],
                recentBuilds: [BuildRun(id: "le-b1", commit: "Index ledger entries", passed: true, finishedAt: time(9, 30, daysAgo: 2, now: now))],
                flakyTests: [],
                health: [.knownBy(["Tom B."])]
            ),
        ]
    }
}
