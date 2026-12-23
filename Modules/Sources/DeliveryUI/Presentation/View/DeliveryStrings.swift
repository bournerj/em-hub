import Foundation

/// Every piece of user-visible text in DeliveryUI, as a typed key into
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
enum DeliveryStrings {

    /// Title of the Delivery screen, at the top of the window.
    static let title = LocalizedStringResource(
        "delivery.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Delivery screen, at the top of the window."
    )

    /// Heading of the table of each team's lead time, on the Head of Engineering's Delivery screen.
    static let sectionLeadTime = LocalizedStringResource(
        "delivery.section.lead_time",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of each team's lead time, on the Head of Engineering's Delivery screen."
    )

    /// Beside the lead time heading: teams are listed alphabetically and each is compared only with its own earlier weeks.
    static let metaLeadTimeByTeam = LocalizedStringResource(
        "delivery.meta.lead_time_by_team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside the lead time heading: teams are listed alphabetically and each is compared only with its own earlier weeks."
    )

    /// Column heading: a team's lead time over the last four weeks.
    static let columnLastFourWeeks = LocalizedStringResource(
        "delivery.column.last_four_weeks",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team's lead time over the last four weeks."
    )

    /// Column heading: a team's lead time over the four weeks before the last four.
    static let columnBeforeThat = LocalizedStringResource(
        "delivery.column.before_that",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team's lead time over the four weeks before the last four."
    )

    /// Column heading: whether a team's lead time is getting longer or shorter.
    static let columnTrend = LocalizedStringResource(
        "delivery.column.trend",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: whether a team's lead time is getting longer or shorter."
    )

    /// A team's lead time is longer than before. %@ is how much, such as '25%'.
    static func trendLonger(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.trend.longer",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A team's lead time is longer than before. %@ is how much, such as '25%'."
        )
    }

    /// A team's lead time is shorter than before. %@ is how much, such as '12%'.
    static func trendShorter(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.trend.shorter",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A team's lead time is shorter than before. %@ is how much, such as '12%'."
        )
    }

    /// A team's lead time is about the same as before.
    static let trendSteady = LocalizedStringResource(
        "delivery.trend.steady",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A team's lead time is about the same as before."
    )

    /// Shown when a team has too little history to compare its lead time with earlier weeks.
    static let trendNoComparison = LocalizedStringResource(
        "delivery.trend.no_comparison",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when a team has too little history to compare its lead time with earlier weeks."
    )

    /// Shown in a table cell when a team has no lead time figure.
    static let noLeadTime = LocalizedStringResource(
        "delivery.empty.lead_time",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown in a table cell when a team has no lead time figure."
    )

    /// Name of a delivery figure: how long work takes from its first commit to running in production. Shown above the figure.
    static let metricLeadTime = LocalizedStringResource(
        "delivery.metric.lead_time",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a delivery figure: how long work takes from its first commit to running in production. Shown above the figure."
    )

    /// A length of time in days. %@ is the number such as '3.4'.
    static func valueDays(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.value.days",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in days. %@ is the number such as '3.4'."
        )
    }

    /// Under the lead time figure: about the same as the weeks before.
    static let noteLeadTimeSteady = LocalizedStringResource(
        "delivery.note.lead_time_steady",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the lead time figure: about the same as the weeks before."
    )

    /// Under the lead time figure when there is too little history to compare. %lld is how many weeks it covers.
    static func noteLeadTimeWeeks(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.note.lead_time_weeks",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the lead time figure when there is too little history to compare. %lld is how many weeks it covers."
        )
    }

    /// Title of the chart of lead time week by week.
    static let leadTimeChartTitle = LocalizedStringResource(
        "delivery.chart.lead_time_title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the chart of lead time week by week."
    )

    /// Under the last bar of the lead time chart: last week's figure. %@ is the length such as '3.4 days'.
    static func leadTimeChartEnd(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.chart.lead_time_end",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the last bar of the lead time chart: last week's figure. %@ is the length such as '3.4 days'."
        )
    }

    /// Read aloud for the lead time chart, after its title. %lld is how many weeks it covers; %@ is a sentence about last week.
    static func leadTimeChartSummary(_ a: Int, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.chart.lead_time_summary",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Read aloud for the lead time chart, after its title. %lld is how many weeks it covers; %@ is a sentence about last week."
        )
    }

    /// Short description beside the Delivery title for the Head of Engineering.
    static let subtitleRollup = LocalizedStringResource(
        "delivery.subtitle.rollup",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the Delivery title for the Head of Engineering."
    )

    /// Heading of the roadmap of what each team is building.
    static let sectionRoadmap = LocalizedStringResource(
        "delivery.section.roadmap",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the roadmap of what each team is building."
    )

    /// Beside the roadmap heading: the first and last month shown. The first %@ is the first month such as 'December', the second the last such as 'April'.
    static func metaRoadmapRange(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.meta.roadmap_range",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside the roadmap heading: the first and last month shown. The first %@ is the first month such as 'December', the second the last such as 'April'."
        )
    }

    /// A roadmap item behind plan. The first %@ is its title, the second how late, such as '2 weeks'.
    static func roadmapLate(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.roadmap.late",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A roadmap item behind plan. The first %@ is its title, the second how late, such as '2 weeks'."
        )
    }

    /// A roadmap item read aloud. The first %@ is its title, the second its start date, the third its end date.
    static func roadmapSpoken(_ a: String, _ b: String, _ c: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.roadmap.spoken",
            defaultValue: "\(a) \(b) \(c)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A roadmap item read aloud. The first %@ is its title, the second its start date, the third its end date."
        )
    }

    /// Heading of the table of work that one team is waiting on another to finish.
    static let sectionCrossTeam = LocalizedStringResource(
        "delivery.section.cross_team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of work that one team is waiting on another to finish."
    )

    /// Beside a heading: the items waiting longest come first.
    static let metaOldestFirst = LocalizedStringResource(
        "delivery.meta.oldest_first",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the items waiting longest come first."
    )

    /// Column heading: the team that is waiting.
    static let columnTeam = LocalizedStringResource(
        "delivery.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the team that is waiting."
    )

    /// Beside the Delivery title: which sprint it is and how far through. The first %lld is the sprint number, the second the day, the third how many days the sprint has.
    static func subtitleSprint(_ a: Int, _ b: Int, _ c: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.subtitle.sprint",
            defaultValue: "\(a) \(b) \(c)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside the Delivery title: which sprint it is and how far through. The first %lld is the sprint number, the second the day, the third how many days the sprint has."
        )
    }

    /// Beside the Delivery title while the sprint is not known yet.
    static let subtitleLoading = LocalizedStringResource(
        "delivery.subtitle.loading",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside the Delivery title while the sprint is not known yet."
    )

    /// Shown with a spinner while the Delivery screen loads.
    static let loadingScreen = LocalizedStringResource(
        "delivery.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the Delivery screen loads."
    )

    /// Shown when the Delivery screen could not load.
    static let loadFailed = LocalizedStringResource(
        "delivery.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the Delivery screen could not load."
    )

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "delivery.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Name of a delivery figure: how much of the sprint's work is done. Shown above its number.
    static let metricSprintProgress = LocalizedStringResource(
        "delivery.metric.sprint_progress",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a delivery figure: how much of the sprint's work is done. Shown above its number."
    )

    /// Name of a delivery figure: how many pieces of work cannot move. Shown above its number.
    static let metricBlocked = LocalizedStringResource(
        "delivery.metric.blocked",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a delivery figure: how many pieces of work cannot move. Shown above its number."
    )

    /// Name of a delivery figure: the share of work that was not planned at the start of the sprint. Shown above its number.
    static let metricUnplannedWork = LocalizedStringResource(
        "delivery.metric.unplanned_work",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a delivery figure: the share of work that was not planned at the start of the sprint. Shown above its number."
    )

    /// Name of a delivery figure: how many pieces of work were not finished last sprint and moved into this one. Shown above its number.
    static let metricCarriedOver = LocalizedStringResource(
        "delivery.metric.carried_over",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a delivery figure: how many pieces of work were not finished last sprint and moved into this one. Shown above its number."
    )

    /// Name of a delivery figure: the date of the next release. Shown above the date.
    static let metricNextRelease = LocalizedStringResource(
        "delivery.metric.next_release",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a delivery figure: the date of the next release. Shown above the date."
    )

    /// Under the sprint progress: story points finished out of all of them. The first %lld is points done, the second the total.
    static func notePointsDone(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.note.points_done",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the sprint progress: story points finished out of all of them. The first %lld is points done, the second the total."
        )
    }

    /// Under a figure of zero blocked items.
    static let noteNothingBlocked = LocalizedStringResource(
        "delivery.note.nothing_blocked",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a figure of zero blocked items."
    )

    /// Under the blocked figure: the first blocked item and how long it has been blocked. The first %@ is its key such as 'PAY-482', the second a duration such as '4 days'.
    static func noteBlockedItem(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.note.blocked_item",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the blocked figure: the first blocked item and how long it has been blocked. The first %@ is its key such as 'PAY-482', the second a duration such as '4 days'."
        )
    }

    /// Under a figure that has gone up. %@ is the earlier value such as '15%'.
    static func noteUpFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.note.up_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has gone up. %@ is the earlier value such as '15%'."
        )
    }

    /// Under a figure that has gone down. %@ is the earlier value such as '15%'.
    static func noteDownFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.note.down_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has gone down. %@ is the earlier value such as '15%'."
        )
    }

    /// Under the carried over figure. %lld is the number of the earlier sprint.
    static func noteFromSprint(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.note.from_sprint",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the carried over figure. %lld is the number of the earlier sprint."
        )
    }

    /// Under the next release date. The first %@ is the release name such as 'Checkout 4.2', the second how it is going such as 'on track'.
    static func noteRelease(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.note.release",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the next release date. The first %@ is the release name such as 'Checkout 4.2', the second how it is going such as 'on track'."
        )
    }

    /// How a release is going: it will be ready on time. Follows the release name, lower case.
    static let releaseOnTrack = LocalizedStringResource(
        "delivery.release.on_track",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How a release is going: it will be ready on time. Follows the release name, lower case."
    )

    /// How a release is going: it may be late. Follows the release name, lower case.
    static let releaseAtRisk = LocalizedStringResource(
        "delivery.release.at_risk",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How a release is going: it may be late. Follows the release name, lower case."
    )

    /// Heading of the board column for work not started.
    static let columnTodo = LocalizedStringResource(
        "delivery.board.todo",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the board column for work not started."
    )

    /// Heading of the board column for work being done.
    static let columnInProgress = LocalizedStringResource(
        "delivery.board.in_progress",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the board column for work being done."
    )

    /// Heading of the board column for work waiting for a review.
    static let columnInReview = LocalizedStringResource(
        "delivery.board.in_review",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the board column for work waiting for a review."
    )

    /// Heading of the board column for finished work.
    static let columnDone = LocalizedStringResource(
        "delivery.board.done",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the board column for finished work."
    )

    /// A card on the board: the work's key, then its title. The first %@ is the key such as 'PAY-510', the second the title.
    static func cardLine(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.card.line",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A card on the board: the work's key, then its title. The first %@ is the key such as 'PAY-510', the second the title."
        )
    }

    /// A card for work that cannot move. %@ is the key and title, such as 'PAY-482 SSO handover'.
    static func cardBlocked(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.card.blocked",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A card for work that cannot move. %@ is the key and title, such as 'PAY-482 SSO handover'."
        )
    }

    /// Heading of the table of roadmap milestones.
    static let sectionMilestones = LocalizedStringResource(
        "delivery.section.milestones",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of roadmap milestones."
    )

    /// Beside a heading: the milestones cover this quarter and the next.
    static let metaMilestones = LocalizedStringResource(
        "delivery.meta.milestones",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the milestones cover this quarter and the next."
    )

    /// Column heading: a roadmap milestone.
    static let columnMilestone = LocalizedStringResource(
        "delivery.column.milestone",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a roadmap milestone."
    )

    /// Column heading: the date a milestone was planned for.
    static let columnTarget = LocalizedStringResource(
        "delivery.column.target",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the date a milestone was planned for."
    )

    /// Column heading: the date a milestone is now expected.
    static let columnForecast = LocalizedStringResource(
        "delivery.column.forecast",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the date a milestone is now expected."
    )

    /// Heading of the table of work waiting on other teams.
    static let sectionDependencies = LocalizedStringResource(
        "delivery.section.dependencies",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of work waiting on other teams."
    )

    /// Beside a heading: the work spans several teams.
    static let metaDependencies = LocalizedStringResource(
        "delivery.meta.dependencies",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the work spans several teams."
    )

    /// Column heading: a piece of work.
    static let columnWork = LocalizedStringResource(
        "delivery.column.work",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a piece of work."
    )

    /// Column heading: the team a piece of work is waiting for.
    static let columnWaitingOn = LocalizedStringResource(
        "delivery.column.waiting_on",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the team a piece of work is waiting for."
    )

    /// Column heading: how long something has been waiting.
    static let columnAge = LocalizedStringResource(
        "delivery.column.age",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how long something has been waiting."
    )

    /// Small line at the top of a blocked item's panel. %@ is how long it has been blocked, such as '4 days'.
    static func panelBlocked(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.panel.blocked",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Small line at the top of a blocked item's panel. %@ is how long it has been blocked, such as '4 days'."
        )
    }

    /// Label of a line of detail: where the work has got to.
    static let factStatus = LocalizedStringResource(
        "delivery.fact.status",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: where the work has got to."
    )

    /// Label of a line of detail: who is doing the work.
    static let factOwner = LocalizedStringResource(
        "delivery.fact.owner",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: who is doing the work."
    )

    /// Label of a line of detail: the story points, the team's measure of effort.
    static let factPoints = LocalizedStringResource(
        "delivery.fact.points",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the story points, the team's measure of effort."
    )

    /// Label of a line of detail: the team the work is waiting for.
    static let factWaitingOn = LocalizedStringResource(
        "delivery.fact.waiting_on",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the team the work is waiting for."
    )

    /// Label of a line of detail: the roadmap milestone the work belongs to.
    static let factMilestone = LocalizedStringResource(
        "delivery.fact.milestone",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the roadmap milestone the work belongs to."
    )

    /// Shown as the points of work the team has not estimated yet.
    static let pointsNotEstimated = LocalizedStringResource(
        "delivery.points.not_estimated",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown as the points of work the team has not estimated yet."
    )

    /// One thing that happened to a piece of work. The first %@ is the date such as '13 Dec', the second what happened.
    static func eventLine(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "delivery.event.line",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "One thing that happened to a piece of work. The first %@ is the date such as '13 Dec', the second what happened."
        )
    }

    /// Button in the side panel that opens the form for a new action on the viewer's own list.
    static let addAction = LocalizedStringResource(
        "delivery.panel.add_action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button in the side panel that opens the form for a new action on the viewer's own list."
    )

}
