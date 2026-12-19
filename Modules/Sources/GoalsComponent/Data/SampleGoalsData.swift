import Foundation

enum SampleGoalsData {
    /// The next time a calendar date comes round, today included.
    private static func next(month: Int, day: Int, now: Date) -> Date {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: now)
        for candidate in [year, year + 1] {
            if let date = calendar.date(from: DateComponents(year: candidate, month: month, day: day)),
               date >= calendar.startOfDay(for: now) {
                return date
            }
        }
        return now
    }

    static func companyObjectives(now: Date) -> [CompanyObjective] {
        [
            CompanyObjective(id: "grow-payments", title: "Grow completed payments", teamObjectives: [
                TeamObjective(
                    id: "checkout", title: "Make checkout faster and more reliable", team: "Payments", progress: 72,
                    status: .onTrack, keyResults: [
                        KeyResult(id: "p95", title: "p95 API response under 250 ms", value: .measure(240, .milliseconds)),
                        KeyResult(id: "crash-free", title: "Crash-free sessions above 99.8%", value: .measure(99.7, .percent)),
                        KeyResult(id: "checkout-42", title: "Checkout 4.2 released", value: .date(next(month: 1, day: 6, now: now))),
                    ]),
                TeamObjective(
                    id: "passkey", title: "Passkey sign-in", team: "Mobile", progress: 40, status: .atRisk, keyResults: [
                        KeyResult(id: "passkey-beta", title: "Passkey beta released", value: .date(next(month: 1, day: 20, now: now))),
                    ]),
            ]),
            CompanyObjective(id: "improve-margin", title: "Improve margin", teamObjectives: [
                TeamObjective(
                    id: "cost", title: "Cut the cost of each payment", team: "Payments", progress: 55, status: .onTrack,
                    keyResults: [
                        KeyResult(id: "cost-per-1000", title: "Cost per 1,000 payments under £1.80",
                                  value: .currency(1.84, code: "GBP")),
                        KeyResult(id: "ledger-design", title: "Ledger migration designed", value: .done),
                    ]),
                TeamObjective(
                    id: "pipelines", title: "Retire unused data pipelines", team: "Data", progress: 61, status: .onTrack,
                    keyResults: [KeyResult(id: "pipelines-retired", title: "Pipelines retired", value: .fraction(done: 11, of: 18))]),
            ]),
            CompanyObjective(id: "resilient", title: "Build a resilient organisation", teamObjectives: [
                TeamObjective(
                    id: "knowledge", title: "Reduce single points of knowledge", team: "Payments", progress: 25,
                    status: .atRisk, keyResults: [
                        KeyResult(id: "two-owners", title: "Two owners for every service", value: .fraction(done: 12, of: 14)),
                        KeyResult(id: "ledger-successor", title: "Successor named for ledger", value: .notYet),
                    ]),
                TeamObjective(
                    id: "pages", title: "Halve out-of-hours pages", team: "Identity", progress: 50, status: .onTrack,
                    keyResults: [KeyResult(id: "pages-per-week", title: "Out-of-hours pages per week under 6", value: .measure(8, .perWeek))]),
            ]),
        ]
    }
}
