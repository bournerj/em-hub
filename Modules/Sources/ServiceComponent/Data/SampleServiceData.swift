import EMCore
import Foundation

private extension Duration {
    static func hours(_ n: Int) -> Duration { .seconds(n * 3600) }
    static func days(_ n: Int) -> Duration { .seconds(n * 86400) }
}

enum SampleServiceData {
    private static func today(_ hour: Int, _ minute: Int, now: Date) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: now) ?? now
    }

    private static func date(month: Int, day: Int, hour: Int = 0, minute: Int = 0, now: Date) -> Date {
        let year = Calendar.current.component(.year, from: now)
        return Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)) ?? now
    }

    /// How many days of website downtime the headline figure covers.
    static let uptimeWindowDays = 30

    /// Minutes of downtime on an ordinary day, repeating.
    private static let ordinaryDowntime = [0, 0, 1, 0, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 1]

    /// The part of the payment timeouts incident that took the website down.
    static let incidentWebDowntime = 14

    /// Each team's made-up downtime is the ordinary pattern, multiplied and
    /// shifted. A team that isn't listed, or no team, follows it as it is.
    private static let downtimeTeams: [String: (factor: Int, shift: Int)] = [
        "Data": (2, 3), "Identity": (3, 5), "Mobile": (1, 7), "Payments": (1, 0),
    ]

    /// Minutes a team's website was made up as down on a day: a few on ordinary
    /// days. The payment timeouts incident added more for Payments, and for the
    /// figure that isn't any one team's.
    static func webDowntimeMinutes(on day: Date, now: Date, team: String? = nil) -> Int {
        let calendar = Calendar.current
        if team == nil || team == "Payments",
           let incident = incidents(now: now).first(where: { $0.id == "inc-timeouts" }),
           calendar.isDate(incident.started, inSameDayAs: day) {
            return incidentWebDowntime
        }
        let profile = team.flatMap { downtimeTeams[$0] } ?? (factor: 1, shift: 0)
        let dayOfYear = (calendar.ordinality(of: .day, in: .year, for: day) ?? 0) + profile.shift
        return ordinaryDowntime[dayOfYear % ordinaryDowntime.count] * profile.factor
    }

    /// The first and last day of the uptime window: the 30 days ending yesterday.
    static func uptimeWindow(now: Date) -> (first: Date, last: Date) {
        let calendar = Calendar.current
        let last = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now)) ?? now
        return (calendar.date(byAdding: .day, value: -(uptimeWindowDays - 1), to: last) ?? last, last)
    }

    /// - Parameter uptime: The kept history to take the web uptime and error budget
    ///   figures from; they are made up if nil.
    static func overview(now: Date, uptime: UptimeHistory? = nil) -> ServiceOverview {
        ServiceOverview(
            metrics: [
                .init(kind: .ticketsWithinSla, measure: .percent(0.94, decimals: 0), note: .target(.percent(0.95, decimals: 0)), tone: .warn),
                .init(kind: .crashFreeSessions, measure: .percent(0.997, decimals: 1), note: .mobileLevel, tone: .neutral),
                .init(kind: .apiResponseP95, measure: .milliseconds(240), note: .loweredFrom(.milliseconds(290)), tone: .good),
                webUptimeMetric(uptime),
                errorBudgetMetric(uptime),
                .init(kind: .appStoreRating, measure: .rating(4.6), note: .newReviews(12), tone: .neutral),
            ],
            tickets: tickets(now: now),
            incidents: incidents(now: now).map {
                IncidentSummary(id: $0.id, title: $0.title, date: $0.started, severity: $0.severity, actionsOpen: $0.actionsOpen)
            },
            onCall: [
                OnCallShift(id: "now", start: .thisWeek, primary: "Tom B.", secondary: "Aisha K."),
                OnCallShift(id: "next", start: .from(date(month: 12, day: 21, now: now)), primary: "Priya N.", secondary: "Leo M."),
            ],
            pagesOutOfHoursThisWeek: 3,
            uptimeHistory: uptime
        )
    }

    private static func webUptimeMetric(_ history: UptimeHistory?) -> ServiceMetric {
        let target = ServiceNote.target(.percent(UptimeHistory.webTarget, decimals: 1))
        guard let history else { return .init(kind: .webUptime, measure: .percent(0.9996, decimals: 2), note: target, tone: .good) }
        return .init(
            kind: .webUptime, measure: .percent(history.uptime, decimals: 2), note: target,
            tone: history.meets(target: UptimeHistory.webTarget) ? .good : .warn
        )
    }

    /// Worked out from the same history as the uptime figure.
    private static func errorBudgetMetric(_ history: UptimeHistory?) -> ServiceMetric {
        let left = history?.errorBudgetLeft ?? 0.62
        return .init(
            kind: .errorBudgetLeft, measure: .percent(left, decimals: 0),
            note: .target(.percent(UptimeHistory.webTarget, decimals: 1)),
            tone: left < UptimeHistory.lowErrorBudget ? .warn : .neutral
        )
    }

    static func tickets(now: Date) -> [SupportTicket] {
        [
            SupportTicket(
                id: "sup-2291", key: "SUP-2291", title: "Refunds failing for one merchant",
                summary: "Refunds fail when the amount has a partial tax line. A fix is in review.",
                priority: 2, owner: .person("Priya N."), service: "payments-api",
                raised: today(9, 10, now: now), resolveBy: today(14, 0, now: now), slaLeft: .hours(3),
                activity: [
                    ActivityEntry(id: "a1", time: today(9, 10, now: now), text: "Merchant reported the failure"),
                    ActivityEntry(id: "a2", time: today(10, 30, now: now), text: "Cause found in tax rounding"),
                    ActivityEntry(id: "a3", time: today(11, 45, now: now), text: "Fix sent for review, PAY-501"),
                ]
            ),
            SupportTicket(
                id: "sup-2287", key: "SUP-2287", title: "Duplicate receipt emails",
                summary: "Customers get two receipts when a payment is retried.",
                priority: 3, owner: .person("Leo M."), service: "checkout-web",
                raised: today(8, 0, now: now), resolveBy: today(17, 0, now: now), slaLeft: .hours(7),
                activity: [ActivityEntry(id: "b1", time: today(8, 30, now: now), text: "Reproduced in staging")]
            ),
            SupportTicket(
                id: "sup-2279", key: "SUP-2279", title: "Payout report shows wrong currency",
                summary: "Payout reports show pounds for euro accounts.",
                priority: 3, owner: .person("Aisha K."), service: "ledger-service",
                raised: today(9, 0, now: now), resolveBy: today(9, 0, now: now).addingTimeInterval(2 * 86400), slaLeft: .days(2),
                activity: [ActivityEntry(id: "c1", time: today(9, 20, now: now), text: "Assigned to Aisha K.")]
            ),
            SupportTicket(
                id: "sup-2264", key: "SUP-2264", title: "Card form slow on older Android",
                summary: "The card form takes several seconds to open on Android 9 devices.",
                priority: 4, owner: .unassigned, service: "checkout-web",
                raised: today(9, 0, now: now), resolveBy: today(9, 0, now: now).addingTimeInterval(5 * 86400), slaLeft: .days(5),
                activity: []
            ),
        ]
    }

    static func incidents(now: Date) -> [IncidentDetail] {
        func due(_ month: Int, _ day: Int) -> FollowUpStatus {
            let when = date(month: month, day: day, now: now)
            return .open(due: when, isPastDue: when < now)
        }
        return [
            IncidentDetail(
                id: "inc-timeouts", title: "Payment timeouts", severity: 2, isResolved: true,
                started: date(month: 12, day: 3, hour: 14, minute: 2, now: now),
                ended: date(month: 12, day: 3, hour: 14, minute: 49, now: now),
                paymentsAffected: 1280, shareOfPeriod: 0.03,
                timeline: [
                    ActivityEntry(id: "t1", time: date(month: 12, day: 3, hour: 14, minute: 2, now: now), text: "Alert: API response time over 2 seconds"),
                    ActivityEntry(id: "t2", time: date(month: 12, day: 3, hour: 14, minute: 6, now: now), text: "Tom B. took the incident"),
                    ActivityEntry(id: "t3", time: date(month: 12, day: 3, hour: 14, minute: 21, now: now), text: "Cause found: database connection pool exhausted"),
                    ActivityEntry(id: "t4", time: date(month: 12, day: 3, hour: 14, minute: 38, now: now), text: "Pool limit raised and API restarted"),
                    ActivityEntry(id: "t5", time: date(month: 12, day: 3, hour: 14, minute: 49, now: now), text: "Response times back to normal"),
                ],
                followUps: [
                    FollowUp(id: "f1", title: "Alert on connection pool use", owner: "Tom B.", status: due(12, 10)),
                    FollowUp(id: "f2", title: "Load test before the January release", owner: "Aisha K.", status: due(12, 30)),
                    FollowUp(id: "f3", title: "Write the runbook", owner: "Priya N.", status: .done),
                ],
                review: IncidentReview(
                    summary: "The pool limit had not changed since traffic doubled. No alert watched it.",
                    ledBy: "Tom B.", service: "payments-api", errorBudgetUsed: 0.18, supportTickets: 14,
                    linked: [
                        .risk("capacity limits are not monitored"),
                        .work(key: "PAY-468", title: "Raise pool limit", isDone: true),
                    ]
                )
            ),
            IncidentDetail(
                id: "inc-payouts", title: "Delayed payouts", severity: 3, isResolved: true,
                started: date(month: 11, day: 24, hour: 6, minute: 30, now: now),
                ended: date(month: 11, day: 24, hour: 9, minute: 10, now: now),
                paymentsAffected: 310, shareOfPeriod: 0.01,
                timeline: [
                    ActivityEntry(id: "p1", time: date(month: 11, day: 24, hour: 6, minute: 30, now: now), text: "Payout batch did not start"),
                    ActivityEntry(id: "p2", time: date(month: 11, day: 24, hour: 9, minute: 10, now: now), text: "Batch rerun and completed"),
                ],
                followUps: [FollowUp(id: "pf1", title: "Alert when a batch does not start", owner: "Aisha K.", status: .done)],
                review: IncidentReview(
                    summary: "A scheduler change skipped the early batch. Payouts arrived a few hours late.",
                    ledBy: "Aisha K.", service: "ledger-service", errorBudgetUsed: 0.04, supportTickets: 3, linked: []
                )
            ),
        ]
    }
}
