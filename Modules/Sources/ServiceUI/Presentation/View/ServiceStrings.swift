import Foundation

/// Every piece of user-visible text in ServiceUI, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
///
/// Strings that take a value (a name, a count) are functions. The catalog
/// holds the sentence with a placeholder (`%@`, `%lld`); the default value in
/// code is only the value itself, so there's no English here. Counts use the
/// catalog's plural variations, so each language gets its own plural rules.
enum ServiceStrings {

    /// Title of the Service screen, at the top of the window.
    static let title = LocalizedStringResource(
        "service.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Service screen, at the top of the window."
    )

    /// Title of the chart of how long the website was down on each day.
    static let uptimeChartTitle = LocalizedStringResource(
        "service.chart.uptime_title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the chart of how long the website was down on each day."
    )

    /// Under the last bar of the downtime chart: the day with the most downtime. %@ is the date such as '3 Dec', %lld is the minutes down.
    static func uptimeEndWorst(_ a: String, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.chart.uptime_end_worst",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the last bar of the downtime chart: the day with the most downtime. %@ is the date such as '3 Dec', %lld is the minutes down."
        )
    }

    /// Under the last bar of the downtime chart when the website had no downtime in the period.
    static let uptimeEndNone = LocalizedStringResource(
        "service.chart.uptime_end_none",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the last bar of the downtime chart when the website had no downtime in the period."
    )

    /// Read aloud for the downtime chart, after its title. %lld is how many days the chart covers; the %@ is a sentence about the worst day.
    static func uptimeSummary(_ a: Int, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.chart.uptime_summary",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Read aloud for the downtime chart, after its title. %lld is how many days the chart covers; the %@ is a sentence about the worst day."
        )
    }

    /// Short description beside the Service title for the Head of Engineering.
    static let subtitleRollup = LocalizedStringResource(
        "service.subtitle.rollup",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the Service title for the Head of Engineering."
    )

    /// Name of a service figure: how many severity 1 and 2 incidents there were. Shown above its number.
    static let metricMajorIncidents = LocalizedStringResource(
        "service.metric.major_incidents",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a service figure: how many severity 1 and 2 incidents there were. Shown above its number."
    )

    /// Under a figure that meets its target.
    static let noteOnTarget = LocalizedStringResource(
        "service.note.on_target",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a figure that meets its target."
    )

    /// Under a figure that has fallen from an earlier number. %lld is that number.
    static func noteDownFromCount(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.note.down_from_count",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has fallen from an earlier number. %lld is that number."
        )
    }

    /// Heading of the table of service health for each team.
    static let sectionHealthByTeam = LocalizedStringResource(
        "service.section.health_by_team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of service health for each team."
    )

    /// Column heading: a team.
    static let columnTeam = LocalizedStringResource(
        "service.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team."
    )

    /// Column heading: the share of a team's tickets resolved within their SLA.
    static let columnWithinSla = LocalizedStringResource(
        "service.column.within_sla",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the share of a team's tickets resolved within their SLA."
    )

    /// Column heading: how much of the time a team's services were up.
    static let columnUptime = LocalizedStringResource(
        "service.column.uptime",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how much of the time a team's services were up."
    )

    /// Column heading: how much of a team's error budget is left.
    static let columnErrorBudget = LocalizedStringResource(
        "service.column.error_budget",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how much of a team's error budget is left."
    )

    /// Column heading: how many times a team was paged outside working hours.
    static let columnOutOfHoursPages = LocalizedStringResource(
        "service.column.out_of_hours_pages",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many times a team was paged outside working hours."
    )

    /// Heading of the table of major incidents across teams.
    static let sectionMajorIncidents = LocalizedStringResource(
        "service.section.major_incidents",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of major incidents across teams."
    )

    /// Beside a heading: only the two most serious levels of incident are listed.
    static let metaSeverity1And2 = LocalizedStringResource(
        "service.meta.severity_1_and_2",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: only the two most serious levels of incident are listed."
    )

    /// Short description beside the Service title.
    static let subtitle = LocalizedStringResource(
        "service.subtitle",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the Service title."
    )

    /// Shown with a spinner while the Service screen loads.
    static let loadingScreen = LocalizedStringResource(
        "service.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the Service screen loads."
    )

    /// Shown when the Service screen could not load.
    static let loadFailed = LocalizedStringResource(
        "service.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the Service screen could not load."
    )

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "service.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Heading of the table of support tickets.
    static let sectionTickets = LocalizedStringResource(
        "service.section.tickets",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of support tickets."
    )

    /// Beside a heading: the tickets closest to breaching their deadline come first.
    static let metaSortedByTimeLeft = LocalizedStringResource(
        "service.meta.sorted_by_time_left",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the tickets closest to breaching their deadline come first."
    )

    /// Column heading: a support ticket.
    static let columnTicket = LocalizedStringResource(
        "service.column.ticket",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a support ticket."
    )

    /// Column heading: how urgent a ticket is.
    static let columnPriority = LocalizedStringResource(
        "service.column.priority",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how urgent a ticket is."
    )

    /// Column heading: who has a ticket.
    static let columnOwner = LocalizedStringResource(
        "service.column.owner",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: who has a ticket."
    )

    /// Column heading: time left before the ticket's deadline (its SLA) is missed.
    static let columnSlaLeft = LocalizedStringResource(
        "service.column.sla_left",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: time left before the ticket's deadline (its SLA) is missed."
    )

    /// A ticket in the table: its key, then its title. The first %@ is the key such as 'SUP-2291', the second the title.
    static func ticketLine(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.ticket.line",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A ticket in the table: its key, then its title. The first %@ is the key such as 'SUP-2291', the second the title."
        )
    }

    /// A ticket's priority. %lld is the level, 1 being most urgent. Keep it short.
    static func priority(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.ticket.priority",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A ticket's priority. %lld is the level, 1 being most urgent. Keep it short."
        )
    }

    /// Shown as the owner of a ticket nobody has yet.
    static let ownerUnassigned = LocalizedStringResource(
        "service.ticket.owner_unassigned",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown as the owner of a ticket nobody has yet."
    )

    /// Heading of the table of incidents and their follow-up work.
    static let sectionIncidents = LocalizedStringResource(
        "service.section.incidents",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of incidents and their follow-up work."
    )

    /// Beside a heading: the list covers the last 30 days.
    static let metaLast30Days = LocalizedStringResource(
        "service.meta.last_30_days",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the list covers the last 30 days."
    )

    /// Column heading: an incident.
    static let columnIncident = LocalizedStringResource(
        "service.column.incident",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: an incident."
    )

    /// Column heading: how serious an incident was.
    static let columnSeverity = LocalizedStringResource(
        "service.column.severity",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how serious an incident was."
    )

    /// Column heading: how many follow-up actions are still open.
    static let columnActionsOpen = LocalizedStringResource(
        "service.column.actions_open",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many follow-up actions are still open."
    )

    /// An incident in the table: its title, then its date. The first %@ is the title such as 'Payment timeouts', the second the date such as '3 Dec'.
    static func incidentLine(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.incident.line",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "An incident in the table: its title, then its date. The first %@ is the title such as 'Payment timeouts', the second the date such as '3 Dec'."
        )
    }

    /// How serious an incident was. %lld is the level, 1 being worst.
    static func severity(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.incident.severity",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "How serious an incident was. %lld is the level, 1 being worst."
        )
    }

    /// Heading of the table of who is on call.
    static let sectionOnCall = LocalizedStringResource(
        "service.section.on_call",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of who is on call."
    )

    /// Beside the on call heading: how many alerts woke someone outside working hours this week. %lld is the number.
    static func pagesOutOfHours(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.on_call.pages_out_of_hours",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside the on call heading: how many alerts woke someone outside working hours this week. %lld is the number."
        )
    }

    /// Column heading: the period someone is on call.
    static let columnWhen = LocalizedStringResource(
        "service.column.when",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the period someone is on call."
    )

    /// Column heading: the person who is called first.
    static let columnPrimary = LocalizedStringResource(
        "service.column.primary",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the person who is called first."
    )

    /// Column heading: the person who is called if the first cannot answer.
    static let columnSecondary = LocalizedStringResource(
        "service.column.secondary",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the person who is called if the first cannot answer."
    )

    /// The current on call period.
    static let shiftThisWeek = LocalizedStringResource(
        "service.on_call.this_week",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The current on call period."
    )

    /// The next on call period starts on a date. %@ is the date such as '21 December'.
    static func shiftFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.on_call.from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "The next on call period starts on a date. %@ is the date such as '21 December'."
        )
    }

    /// A length of time in milliseconds. %@ is the number.
    static func unitMilliseconds(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.unit.milliseconds",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in milliseconds. %@ is the number."
        )
    }

    /// A length of time in minutes. %@ is the number.
    static func unitMinutes(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.unit.minutes",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in minutes. %@ is the number."
        )
    }

    /// Under a figure that has a target. %@ is the target such as '95%'.
    static func noteTarget(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.note.target",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has a target. %@ is the target such as '95%'."
        )
    }

    /// Under a figure that has gone down. %@ is the earlier value such as '290 ms'.
    static func noteLoweredFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.note.lowered_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has gone down. %@ is the earlier value such as '290 ms'."
        )
    }

    /// Under the crash-free figure: it is for mobile and has not changed.
    static let noteMobileLevel = LocalizedStringResource(
        "service.note.mobile_level",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the crash-free figure: it is for mobile and has not changed."
    )

    /// Under the app store rating. %lld is how many reviews are new.
    static func noteNewReviews(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.note.new_reviews",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the app store rating. %lld is how many reviews are new."
        )
    }

    /// Small line at the top of the ticket panel. The first %@ is the priority such as 'P2', the second the time left such as '3 hours'.
    static func panelEyebrow(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.panel.ticket_eyebrow",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Small line at the top of the ticket panel. The first %@ is the priority such as 'P2', the second the time left such as '3 hours'."
        )
    }

    /// Label of a line of detail: the ticket's key.
    static let factTicket = LocalizedStringResource(
        "service.fact.ticket",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the ticket's key."
    )

    /// Label of a line of detail: when the ticket was opened.
    static let factRaised = LocalizedStringResource(
        "service.fact.raised",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: when the ticket was opened."
    )

    /// Label of a line of detail: the deadline for solving the ticket.
    static let factResolveBy = LocalizedStringResource(
        "service.fact.resolve_by",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the deadline for solving the ticket."
    )

    /// Label of a line of detail: who has the ticket.
    static let factOwner = LocalizedStringResource(
        "service.fact.owner",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: who has the ticket."
    )

    /// Label of a line of detail: which service the ticket is about.
    static let factService = LocalizedStringResource(
        "service.fact.service",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: which service the ticket is about."
    )

    /// Heading of a ticket's list of things that happened.
    static let sectionActivity = LocalizedStringResource(
        "service.section.activity",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of a ticket's list of things that happened."
    )

    /// One thing that happened on a ticket. The first %@ is the time such as '09:10', the second what happened.
    static func activityLine(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.activity.line",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "One thing that happened on a ticket. The first %@ is the time such as '09:10', the second what happened."
        )
    }

    /// A time today. %@ is the time such as '09:10'.
    static func timeToday(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.time.today",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A time today. %@ is the time such as '09:10'."
        )
    }

    /// A time on an earlier day. The first %@ is the date such as '3 Dec', the second the time.
    static func timeOnDay(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.time.on_day",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A time on an earlier day. The first %@ is the date such as '3 Dec', the second the time."
        )
    }

    /// Shown with a spinner while an incident loads.
    static let loadingIncident = LocalizedStringResource(
        "service.incident.loading",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while an incident loads."
    )

    /// Shown when an incident could not load.
    static let incidentFailed = LocalizedStringResource(
        "service.incident.error_load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when an incident could not load."
    )

    /// Shown when the incident no longer exists.
    static let incidentGone = LocalizedStringResource(
        "service.incident.error_not_found",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the incident no longer exists."
    )

    /// Name of the figure showing how serious the incident was.
    static let statSeverity = LocalizedStringResource(
        "service.stat.severity",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing how serious the incident was."
    )

    /// Name of the figure showing how long the incident lasted.
    static let statDuration = LocalizedStringResource(
        "service.stat.duration",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing how long the incident lasted."
    )

    /// Name of the figure showing how many payments were affected.
    static let statPaymentsAffected = LocalizedStringResource(
        "service.stat.payments_affected",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing how many payments were affected."
    )

    /// Name of the figure showing how many follow-up actions are open.
    static let statActionsOpen = LocalizedStringResource(
        "service.stat.actions_open",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing how many follow-up actions are open."
    )

    /// Under the severity: the incident is over.
    static let noteResolved = LocalizedStringResource(
        "service.incident.note_resolved",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the severity: the incident is over."
    )

    /// Under the severity: the incident is still going on.
    static let noteOngoing = LocalizedStringResource(
        "service.incident.note_ongoing",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the severity: the incident is still going on."
    )

    /// Under the duration: when it started and ended. The first %@ is the start time, the second the end time.
    static func noteTimeRange(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.incident.note_time_range",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the duration: when it started and ended. The first %@ is the start time, the second the end time."
        )
    }

    /// Under the payments affected: their share of all payments in the period. %@ is a percentage such as '3%'.
    static func noteShareOfPeriod(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.incident.note_share_of_period",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the payments affected: their share of all payments in the period. %@ is a percentage such as '3%'."
        )
    }

    /// Under the actions open: how many are late. %lld is the number.
    static func notePastDue(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.incident.note_past_due",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the actions open: how many are late. %lld is the number."
        )
    }

    /// Heading of the list of what happened during the incident.
    static let sectionTimeline = LocalizedStringResource(
        "service.incident.section_timeline",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the list of what happened during the incident."
    )

    /// Column heading: a description of what happened.
    static let columnWhatHappened = LocalizedStringResource(
        "service.column.what_happened",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a description of what happened."
    )

    /// Column heading: when something happened.
    static let columnTime = LocalizedStringResource(
        "service.column.time",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: when something happened."
    )

    /// Heading of the list of work agreed after the incident.
    static let sectionFollowUps = LocalizedStringResource(
        "service.incident.section_follow_ups",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the list of work agreed after the incident."
    )

    /// Beside the follow-up actions heading: the work came out of the incident review.
    static let metaFromReview = LocalizedStringResource(
        "service.incident.meta_from_review",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside the follow-up actions heading: the work came out of the incident review."
    )

    /// Column heading: a piece of follow-up work.
    static let columnAction = LocalizedStringResource(
        "service.column.action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a piece of follow-up work."
    )

    /// Column heading: when a piece of work is due.
    static let columnDue = LocalizedStringResource(
        "service.column.due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: when a piece of work is due."
    )

    /// Shown when a piece of follow-up work is finished.
    static let followUpDone = LocalizedStringResource(
        "service.incident.follow_up_done",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when a piece of follow-up work is finished."
    )

    /// Small line at the top of the review panel.
    static let reviewEyebrow = LocalizedStringResource(
        "service.review.eyebrow",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Small line at the top of the review panel."
    )

    /// Title of the review panel: what the team learned from the incident.
    static let reviewTitle = LocalizedStringResource(
        "service.review.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the review panel: what the team learned from the incident."
    )

    /// Label of a line of detail: who led the incident response.
    static let factLedBy = LocalizedStringResource(
        "service.review.fact_led_by",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: who led the incident response."
    )

    /// Label of a line of detail: how much of the service's error budget the incident used.
    static let factErrorBudgetUsed = LocalizedStringResource(
        "service.review.fact_error_budget_used",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: how much of the service's error budget the incident used."
    )

    /// Label of a line of detail: how many support tickets the incident caused.
    static let factSupportTickets = LocalizedStringResource(
        "service.review.fact_support_tickets",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: how many support tickets the incident caused."
    )

    /// Heading of the list of risks and work linked to the incident.
    static let sectionLinked = LocalizedStringResource(
        "service.review.section_linked",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the list of risks and work linked to the incident."
    )

    /// A risk linked to the incident. %@ describes the risk.
    static func linkedRisk(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.review.linked_risk",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A risk linked to the incident. %@ describes the risk."
        )
    }

    /// Work linked to the incident. The first %@ is its key such as 'PAY-468', the second its title.
    static func linkedWork(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.review.linked_work",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Work linked to the incident. The first %@ is its key such as 'PAY-468', the second its title."
        )
    }

    /// Work linked to the incident that is finished. The first %@ is its key, the second its title.
    static func linkedWorkDone(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "service.review.linked_work_done",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Work linked to the incident that is finished. The first %@ is its key, the second its title."
        )
    }

    /// Name of a service measure: 'Tickets within SLA'. Shown above its figure.
    static let metricTicketsWithinSla = LocalizedStringResource(
        "service.metric.tickets_within_sla",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a service measure: 'Tickets within SLA'. Shown above its figure."
    )

    /// Name of a service measure: 'Crash-free sessions'. Shown above its figure.
    static let metricCrashFreeSessions = LocalizedStringResource(
        "service.metric.crash_free_sessions",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a service measure: 'Crash-free sessions'. Shown above its figure."
    )

    /// Name of a service measure: 'API response, p95'. Shown above its figure.
    static let metricApiResponseP95 = LocalizedStringResource(
        "service.metric.api_response_p95",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a service measure: 'API response, p95'. Shown above its figure."
    )

    /// Name of a service measure: 'Web uptime'. Shown above its figure.
    static let metricWebUptime = LocalizedStringResource(
        "service.metric.web_uptime",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a service measure: 'Web uptime'. Shown above its figure."
    )

    /// Name of a service measure: 'Error budget left'. Shown above its figure.
    static let metricErrorBudgetLeft = LocalizedStringResource(
        "service.metric.error_budget_left",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a service measure: 'Error budget left'. Shown above its figure."
    )

    /// Name of a service measure: 'App store rating'. Shown above its figure.
    static let metricAppStoreRating = LocalizedStringResource(
        "service.metric.app_store_rating",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a service measure: 'App store rating'. Shown above its figure."
    )

    /// Button in the side panel that opens the form for a new action on the viewer's own list.
    static let addAction = LocalizedStringResource(
        "service.panel.add_action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button in the side panel that opens the form for a new action on the viewer's own list."
    )

}
