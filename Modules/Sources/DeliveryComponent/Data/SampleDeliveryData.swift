import EMCore
import Foundation

private extension Duration {
    static func days(_ n: Int) -> Duration { .seconds(n * 86400) }
}

enum SampleDeliveryData {
    private static func startOfToday(_ now: Date) -> Date { Calendar.current.startOfDay(for: now) }

    private static func daysAgo(_ n: Int, now: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: -n, to: startOfToday(now)) ?? now
    }

    /// The next time a calendar date comes round, today included.
    private static func next(month: Int, day: Int, now: Date) -> Date {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: now)
        for candidate in [year, year + 1] {
            if let date = calendar.date(from: DateComponents(year: candidate, month: month, day: day)), date >= startOfToday(now) {
                return date
            }
        }
        return startOfToday(now)
    }

    private static func milestone(_ id: String, _ name: String, target: (Int, Int), forecast: (Int, Int), now: Date) -> Milestone {
        let due = next(month: target.0, day: target.1, now: now)
        let days = Calendar.current.dateComponents([.day], from: startOfToday(now), to: due).day ?? 0
        // A forecast earlier in the calendar than its target is in the following year.
        var forecastDate = next(month: forecast.0, day: forecast.1, now: now)
        if forecastDate < due, forecast != target {
            forecastDate = Calendar.current.date(byAdding: .year, value: 1, to: forecastDate) ?? forecastDate
        }
        return Milestone(id: id, name: name, target: due, forecast: forecastDate, targetIn: .days(days))
    }

    static func overview(now: Date) -> DeliveryOverview {
        let items = items(now: now)
        let milestones = milestones(now: now)
        let dependencies = dependencies()

        let total = items.compactMap(\.points).reduce(0, +)
        let done = items.filter { $0.status == .done }.compactMap(\.points).reduce(0, +)
        let blocked = items.filter(\.isBlocked)
        let release = milestones.first

        return DeliveryOverview(
            sprint: Sprint(number: 24, day: 8, length: 10),
            metrics: [
                .init(kind: .sprintProgress, measure: .percent(total == 0 ? 0 : Double(done) / Double(total)),
                      note: .pointsDone(done: done, total: total), tone: .neutral),
                .init(kind: .blocked, measure: .count(blocked.count),
                      note: blocked.first.flatMap { item in item.blocker.map { .blockedItem(key: item.key, age: $0.age) } } ?? .nothingBlocked,
                      tone: blocked.isEmpty ? .good : .bad),
                .init(kind: .unplannedWork, measure: .percent(0.24), note: .upFrom(0.15), tone: .warn),
                .init(kind: .carriedOver, measure: .count(3), note: .fromSprint(23), tone: .neutral),
                .init(kind: .nextRelease, measure: .date(release?.target ?? now),
                      note: .release(name: release?.name ?? "", status: release.map { $0.slip > .zero ? .atRisk : .onTrack } ?? .onTrack),
                      tone: release.map { $0.slip > .zero ? .warn : .good } ?? .neutral),
            ],
            items: items,
            milestones: milestones,
            dependencies: dependencies
        )
    }

    static func items(now: Date) -> [WorkItem] {
        [
            WorkItem(id: "pay-510", key: "PAY-510", title: "Saved card nickname", summary: "Let customers name their saved cards.",
                     status: .todo, owner: "Leo M.", points: nil),
            WorkItem(id: "pay-512", key: "PAY-512", title: "Export refunds CSV", summary: "Finance can download refunds for a date range.",
                     status: .todo, owner: "Priya N.", points: nil),
            WorkItem(id: "pay-501", key: "PAY-501", title: "Partial tax refunds", summary: "Refunds keep working when the amount has a partial tax line.",
                     status: .inProgress, owner: "Priya N.", points: 2, milestone: "Checkout 4.2"),
            WorkItem(id: "pay-495", key: "PAY-495", title: "New address form", summary: "A shorter address form with postcode lookup.",
                     status: .inProgress, owner: "Leo M.", points: 1, milestone: "Checkout 4.2"),
            WorkItem(
                id: "pay-482", key: "PAY-482", title: "SSO handover",
                summary: "Waiting for the Identity team to publish the new token endpoint.",
                status: .inProgress, owner: "Aisha K.", points: 5, milestone: "Checkout 4.2",
                blocker: Blocker(waitingOn: "Identity team", age: .days(4)),
                history: [
                    WorkEvent(id: "e1", date: daysAgo(4, now: now), text: "Marked as blocked"),
                    WorkEvent(id: "e2", date: daysAgo(2, now: now), text: "Asked Identity for a date"),
                ]
            ),
            WorkItem(id: "pay-488", key: "PAY-488", title: "3DS retry", summary: "Retry a failed 3-D Secure check once before declining.",
                     status: .inReview, owner: "Tom B.", points: 1, milestone: "Checkout 4.2"),
            WorkItem(id: "pay-491", key: "PAY-491", title: "Fee rounding", summary: "Round fees the same way on receipts and in the ledger.",
                     status: .inReview, owner: "Aisha K.", points: 1),
            WorkItem(id: "pay-470", key: "PAY-470", title: "Wallet button", summary: "Pay with a wallet from the basket.",
                     status: .done, owner: "Leo M.", points: 8, milestone: "Checkout 4.2"),
            WorkItem(id: "pay-475", key: "PAY-475", title: "Receipt emails", summary: "Send a receipt after every payment.",
                     status: .done, owner: "Priya N.", points: 5),
            WorkItem(id: "pay-479", key: "PAY-479", title: "Audit log", summary: "Record who changed payment settings.",
                     status: .done, owner: "Tom B.", points: 8),
        ]
    }

    static func milestones(now: Date) -> [Milestone] {
        [
            milestone("checkout", "Checkout 4.2", target: (1, 6), forecast: (1, 6), now: now),
            milestone("passkey", "Passkey sign-in", target: (1, 30), forecast: (2, 13), now: now),
            milestone("ledger", "Ledger migration", target: (3, 27), forecast: (3, 27), now: now),
        ]
    }

    static func dependencies() -> [Dependency] {
        [
            Dependency(id: "d1", key: "PAY-482", title: "SSO handover", waitingOn: "Identity team", age: .days(4)),
            Dependency(id: "d2", key: nil, title: "Passkey sign-in", waitingOn: "Mobile team", age: .days(2)),
        ]
    }
}
