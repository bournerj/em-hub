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

    // MARK: Lead time

    /// How many weeks of lead time are kept and shown.
    static let leadTimeWeeks = 12

    /// Made-up weekly medians in days, repeating by week of the year.
    private static let leadTimePattern = [3.4, 3.1, 3.8, 3.5, 3.2, 3.6, 4.1, 3.7, 3.3, 3.9, 4.4, 3.6]

    private static let isoCalendar = Calendar(identifier: .iso8601)

    /// The Monday of the week a date is in.
    static func weekStart(_ date: Date) -> Date {
        isoCalendar.dateInterval(of: .weekOfYear, for: date)?.start ?? isoCalendar.startOfDay(for: date)
    }

    /// The Mondays of the last twelve whole weeks, oldest first. This week is
    /// left out because it isn't over.
    static func leadTimeWeekStarts(now: Date) -> [Date] {
        let thisWeek = weekStart(now)
        return (1...leadTimeWeeks).reversed().compactMap { isoCalendar.date(byAdding: .weekOfYear, value: -$0, to: thisWeek) }
    }

    /// Each team's made-up lead time runs at a different level and moves
    /// differently from the others': a factor on the pattern and a shift in it.
    /// A team that isn't listed, or no team, follows the pattern as it is.
    private static let leadTimeTeams: [String: (factor: Double, shift: Int)] = [
        "Data": (1.1, 3), "Identity": (0.9, 5), "Mobile": (1.2, 7), "Payments": (1.0, 0),
    ]

    /// What the median lead time was made up as for a team's week, in days to one decimal.
    static func leadTimeDays(weekStarting monday: Date, team: String? = nil) -> Double {
        let profile = team.flatMap { leadTimeTeams[$0] } ?? (factor: 1.0, shift: 0)
        let week = isoCalendar.component(.weekOfYear, from: monday) + profile.shift
        return (leadTimePattern[week % leadTimePattern.count] * profile.factor * 10).rounded() / 10
    }

    static func leadTimeHistory(now: Date, team: String? = nil) -> LeadTimeHistory {
        let weeks = leadTimeWeekStarts(now: now)
        return LeadTimeHistory(firstWeek: weeks.first ?? now, medianDays: weeks.map { leadTimeDays(weekStarting: $0, team: team) })
    }

    static func leadTimeMetric(_ history: LeadTimeHistory) -> DeliveryMetric {
        let note: DeliveryNote
        if let change = history.change, let earlier = history.earlier {
            if change >= 0.1 { note = .leadTimeUp(from: earlier) }
            else if change <= -0.1 { note = .leadTimeDown(from: earlier) }
            else { note = .leadTimeSteady }
        } else {
            note = .leadTimeWeeks(history.medianDays.count)
        }
        return DeliveryMetric(kind: .leadTime, measure: .days(history.recent ?? 0), note: note, tone: history.tone)
    }

    /// - Parameter leadTime: The kept history to take the lead time figure from; made up if nil.
    static func overview(now: Date, leadTime given: LeadTimeHistory? = nil) -> DeliveryOverview {
        let leadTime = given ?? leadTimeHistory(now: now)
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
                leadTimeMetric(leadTime),
            ],
            items: items,
            milestones: milestones,
            dependencies: dependencies,
            leadTime: leadTime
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
