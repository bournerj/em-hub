import Foundation

private extension Duration {
    static func days(_ n: Int) -> Duration { .seconds(n * 86400) }
}

enum SampleRisksData {
    private static func startOfDay(_ now: Date) -> Date { Calendar.current.startOfDay(for: now) }

    /// The next time a calendar date comes round, today included.
    private static func next(month: Int, day: Int, now: Date) -> Date {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: now)
        for candidate in [year, year + 1] {
            if let date = calendar.date(from: DateComponents(year: candidate, month: month, day: day)), date >= startOfDay(now) {
                return date
            }
        }
        return startOfDay(now)
    }

    /// The last time a calendar date came round, today included.
    private static func previous(month: Int, day: Int, now: Date) -> Date {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: now)
        for candidate in [year, year - 1] {
            if let date = calendar.date(from: DateComponents(year: candidate, month: month, day: day)), date <= startOfDay(now) {
                return date
            }
        }
        return startOfDay(now)
    }

    private static func until(_ date: Date, now: Date) -> Duration {
        let days = Calendar.current.dateComponents([.day], from: startOfDay(now), to: date).day ?? 0
        return .days(days)
    }

    private static func risk(
        _ id: String, _ title: String, _ summary: String, level: RiskLevel, owner: String, teams: [String],
        sharing: RiskSharing, raised: (Int, Int), review: (Int, Int), service: String? = nil, mitigation: [String] = [],
        acknowledged: (Int, Int)? = nil, now: Date
    ) -> Risk {
        let reviewDate = next(month: review.0, day: review.1, now: now)
        return Risk(
            id: id, title: title, summary: summary, level: level, owner: owner, teams: teams, sharing: sharing,
            raised: previous(month: raised.0, day: raised.1, now: now), review: reviewDate,
            reviewIn: until(reviewDate, now: now), service: service, mitigation: mitigation,
            acknowledged: acknowledged.map { previous(month: $0.0, day: $0.1, now: now) }
        )
    }

    static func risks(now: Date) -> [Risk] {
        [
            risk("risk-ledger", "Only one person understands the ledger service",
                 "If they are away, incidents and the migration both stall.",
                 level: .high, owner: "Sam O.", teams: ["Payments"], sharing: .escalated,
                 raised: (12, 2), review: (1, 8), service: "ledger-service",
                 mitigation: ["Pair a second engineer from January", "Write the ledger runbook"],
                 acknowledged: (12, 16), now: now),
            risk("risk-passkey", "Passkey sign-in depends on Mobile team capacity",
                 "The Mobile team is also committed to the card reader work in the same sprints.",
                 level: .medium, owner: "Aisha K.", teams: ["Payments", "Mobile"], sharing: .escalated,
                 raised: (12, 1), review: (12, 22), mitigation: ["Agree the sprint split with Mobile"], now: now),
            risk("risk-postgres", "Postgres 14 reaches end of life before migration",
                 "Security fixes stop before the planned move to Postgres 17 finishes.",
                 level: .medium, owner: "Tom B.", teams: ["Payments"], sharing: .teamOnly,
                 raised: (11, 20), review: (1, 15), service: "ledger-service",
                 mitigation: ["Migration rehearsal booked for January"], now: now),
            risk("risk-holiday", "Holiday cover is thin from 24 to 28 December",
                 "Only two engineers are on call across the four days.",
                 level: .low, owner: "Sam O.", teams: ["Payments"], sharing: .teamOnly,
                 raised: (12, 10), review: (12, 21), mitigation: ["Ask Identity for a backup on call"], now: now),
            risk("risk-identity-oncall", "Out-of-hours load on Identity is rising",
                 "Pages outside working hours have doubled over the last two months.",
                 level: .medium, owner: "Nadia R.", teams: ["Identity"], sharing: .shared,
                 raised: (11, 28), review: (1, 5), mitigation: ["Review alert thresholds"], now: now),
            risk("risk-identity-vendor", "Identity vendor contract ends in March",
                 "A renewal or replacement has to be decided before then.",
                 level: .high, owner: "Nadia R.", teams: ["Identity"], sharing: .teamOnly,
                 raised: (12, 5), review: (1, 12), now: now),
        ]
    }

    static func decisions(now: Date) -> [Decision] {
        [
            Decision(id: "dec-freeze", title: "Freeze releases from 23 December to 4 January",
                     reason: "Reduced on-call cover", decided: previous(month: 12, day: 14, now: now), teams: [], isShared: true),
            Decision(id: "dec-postgres", title: "Move ledger to Postgres 17, not 16",
                     reason: "Longer support window", decided: previous(month: 12, day: 2, now: now),
                     teams: ["Payments"], isShared: true),
            Decision(id: "dec-kanban", title: "Trial kanban for the platform stream",
                     reason: "Too much unplanned work for sprints", decided: previous(month: 11, day: 18, now: now),
                     teams: ["Payments"], isShared: false),
            Decision(id: "dec-identity-rota", title: "Split the Identity on-call rota in two",
                     reason: "Fewer overnight pages per person", decided: previous(month: 12, day: 9, now: now),
                     teams: ["Identity"], isShared: false),
        ]
    }
}
