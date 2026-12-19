import EMCore
import Foundation

enum SampleEngineeringRollupData {
    /// The next first of a month, from the start of today.
    private static func next(month: Int, now: Date) -> Date {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: now)
        for candidate in [year, year + 1] {
            if let date = calendar.date(from: DateComponents(year: candidate, month: month, day: 1)),
               date >= calendar.startOfDay(for: now) {
                return date
            }
        }
        return now
    }

    static func rollup(now: Date) -> EngineeringRollup {
        func team(
            _ name: String, lead: (Double, Double, Tone), deploys: (Double, Double, Tone), failures: (Double, Double, Tone),
            recovery: (Int, Double, Tone), dxi: (Int, Double, Tone)
        ) -> TeamPerformance {
            TeamPerformance(
                team: name,
                leadTime: TeamMetric(measure: .days(lead.0), change: lead.1, tone: lead.2),
                deployments: TeamMetric(measure: .perDay(deploys.0), change: deploys.1, tone: deploys.2),
                changeFailures: TeamMetric(measure: .percent(failures.0), change: failures.1, tone: failures.2),
                recovery: TeamMetric(measure: .minutes(recovery.0), change: recovery.1, tone: recovery.2),
                developerExperience: TeamMetric(measure: .score(dxi.0), change: dxi.1, tone: dxi.2)
            )
        }
        return EngineeringRollup(
            metrics: [
                .init(kind: .leadTime, measure: .days(2.1), note: .loweredFrom(.days(2.6)), tone: .good),
                .init(kind: .deploymentFrequency, measure: .perDay(11), note: .raisedFrom(.perDay(9)), tone: .good),
                .init(kind: .changeFailureRate, measure: .percent(0.08), note: .levelWithLastMonth, tone: .neutral),
                .init(kind: .recoveryTime, measure: .minutes(51), note: .loweredFrom(.minutes(64)), tone: .good),
                .init(kind: .dxiSurvey, measure: .score(69), note: .raisedSince(points: 2, quarter: 3), tone: .good),
            ],
            teams: [
                team("Data", lead: (3.0, -0.2, .neutral), deploys: (1.1, 0, .neutral), failures: (0.07, -1, .neutral),
                     recovery: (70, -5, .neutral), dxi: (66, 1, .neutral)),
                team("Identity", lead: (2.2, -0.4, .neutral), deploys: (3.0, 0.6, .neutral), failures: (0.06, 0, .neutral),
                     recovery: (48, -9, .neutral), dxi: (70, 2, .neutral)),
                team("Mobile", lead: (3.8, 0.5, .warn), deploys: (0.4, 0, .neutral), failures: (0.11, 2, .warn),
                     recovery: (65, 0, .neutral), dxi: (65, -3, .warn)),
                team("Payments", lead: (1.8, -0.5, .neutral), deploys: (4.2, 0.3, .neutral), failures: (0.09, 3, .warn),
                     recovery: (42, -13, .neutral), dxi: (71, 3, .neutral)),
            ],
            techDebt: [
                TechDebtItem(id: "postgres", title: "Postgres 14 on ledger-service", team: "Payments", deadline: .beforeMigrationEnds),
                TechDebtItem(id: "sessions", title: "Legacy session library", team: "Identity", deadline: .by(next(month: 6, now: now))),
                TechDebtItem(id: "android", title: "Old Android build tooling", team: "Mobile", deadline: .by(next(month: 4, now: now))),
            ]
        )
    }
}
