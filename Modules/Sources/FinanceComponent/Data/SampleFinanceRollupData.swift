import Foundation

enum SampleFinanceRollupData {
    private static func daysAgo(_ n: Int, now: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: -n, to: Calendar.current.startOfDay(for: now)) ?? now
    }

    static func rollup(now: Date) -> FinanceRollup {
        func gbp(_ amount: Decimal) -> Money { Money(amount) }
        return FinanceRollup(
            month: now,
            through: daysAgo(1, now: now),
            teams: [
                TeamSpend(team: "Data", monthToDate: gbp(20_100), forecast: gbp(39_100), budget: gbp(38_000)),
                TeamSpend(team: "Identity", monthToDate: gbp(13_900), forecast: gbp(27_800), budget: gbp(28_000)),
                TeamSpend(team: "Mobile", monthToDate: gbp(18_590), forecast: gbp(36_800), budget: gbp(33_000)),
                TeamSpend(team: "Payments", monthToDate: gbp(21_610), forecast: gbp(43_200), budget: gbp(41_000)),
            ],
            spikes: [
                TeamSpike(id: "ledger", service: "ledger-service", team: "Payments", date: daysAgo(1, now: now),
                          aboveAverage: 1.55, explanation: .notYet),
                TeamSpike(id: "warehouse", service: "warehouse jobs", team: "Data", date: daysAgo(8, now: now),
                          aboveAverage: 0.60, explanation: .reason("Backfill")),
                TeamSpike(id: "push", service: "push sender", team: "Mobile", date: daysAgo(13, now: now),
                          aboveAverage: 0.45, explanation: .reason("Campaign")),
            ]
        )
    }
}
