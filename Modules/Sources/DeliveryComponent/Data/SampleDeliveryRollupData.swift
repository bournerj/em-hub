import EMCore
import Foundation

enum SampleDeliveryRollupData {
    /// The teams in the made-up organisation, alphabetically.
    static let teams = ["Data", "Identity", "Mobile", "Payments"]

    static func rollup(now: Date) -> DeliveryRollup {
        let calendar = Calendar.current
        let thisMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        func date(monthsAhead months: Int, day: Int) -> Date {
            let month = calendar.date(byAdding: .month, value: months, to: thisMonth) ?? thisMonth
            return calendar.date(byAdding: .day, value: day - 1, to: month) ?? month
        }
        func bar(_ id: String, _ title: String, from: (Int, Int), to: (Int, Int), late: Duration? = nil) -> RoadmapBar {
            RoadmapBar(id: id, title: title, start: date(monthsAhead: from.0, day: from.1), end: date(monthsAhead: to.0, day: to.1), late: late)
        }
        return DeliveryRollup(
            start: thisMonth,
            end: date(monthsAhead: 5, day: 1),
            lanes: [
                RoadmapLane(team: "Data", bars: [bar("reporting", "Reporting rebuild", from: (0, 10), to: (3, 20))]),
                RoadmapLane(team: "Identity", bars: [bar("sso", "Single sign-on for partners", from: (1, 1), to: (2, 25))]),
                RoadmapLane(team: "Mobile", bars: [bar("passkey", "Passkey sign-in", from: (1, 15), to: (3, 1), late: .seconds(14 * 86400))]),
                RoadmapLane(team: "Payments", bars: [bar("checkout", "Checkout 4.2, then ledger migration", from: (0, 15), to: (4, 15))]),
            ],
            dependencies: [
                CrossTeamDependency(id: "sso-handover", work: "SSO handover", team: "Payments", waitingOn: "Identity", age: .seconds(4 * 86400)),
                CrossTeamDependency(id: "passkey", work: "Passkey sign-in", team: "Payments", waitingOn: "Mobile", age: .seconds(2 * 86400)),
                CrossTeamDependency(id: "partner-feed", work: "Partner event feed", team: "Identity", waitingOn: "Data", age: .seconds(86400)),
            ]
        )
    }
}
