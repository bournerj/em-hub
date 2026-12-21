import Foundation

enum SampleServiceRollupData {
    /// The teams in the made-up organisation, alphabetically.
    static let teams = ["Data", "Identity", "Mobile", "Payments"]

    private static func daysAgo(_ n: Int, now: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: -n, to: Calendar.current.startOfDay(for: now)) ?? now
    }

    static func rollup(now: Date) -> ServiceRollup {
        let incidents = [
            TeamIncident(incident: IncidentSummary(id: "login", title: "Login errors for some mobile users",
                                                   date: daysAgo(1, now: now), severity: 2, actionsOpen: 3), team: "Identity"),
            TeamIncident(incident: IncidentSummary(id: "timeouts", title: "Payment timeouts",
                                                   date: daysAgo(14, now: now), severity: 2, actionsOpen: 2), team: "Payments"),
        ]
        return ServiceRollup(
            figures: [
                .init(kind: .ticketsWithinSla, measure: .percent(0.95, decimals: 0), note: .onTarget, tone: .good),
                .init(kind: .majorIncidents, measure: .count(incidents.count), note: .downFrom(3), tone: .good),
                .init(kind: .webUptime, measure: .percent(0.9995, decimals: 2), note: .target(.percent(0.999, decimals: 1)), tone: .good),
                .init(kind: .crashFreeSessions, measure: .percent(0.996, decimals: 1), note: .target(.percent(0.998, decimals: 1)), tone: .warn),
            ],
            teams: [
                TeamService(team: "Data", withinSla: 0.97, uptime: 0.9993, errorBudgetLeft: 0.71, outOfHoursPages: 2),
                TeamService(team: "Identity", withinSla: 0.93, uptime: 0.9991, errorBudgetLeft: 0.28, outOfHoursPages: 9),
                TeamService(team: "Mobile", withinSla: 0.96, uptime: 0.9997, errorBudgetLeft: 0.64, outOfHoursPages: 1),
                TeamService(team: "Payments", withinSla: 0.94, uptime: 0.9996, errorBudgetLeft: 0.62, outOfHoursPages: 3),
            ],
            incidents: incidents
        )
    }
}
