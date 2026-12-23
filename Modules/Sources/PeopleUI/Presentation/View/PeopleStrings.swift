import Foundation

/// Every piece of user-visible text in PeopleUI, as a typed key into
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
enum PeopleStrings {

    /// Title of the People screen, at the top of the window.
    static let title = LocalizedStringResource(
        "people.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the People screen, at the top of the window."
    )

    /// Reminder that what is on screen can only be seen by the engineering manager. Used beside the People title, beside a table heading and at the top of a person's panel.
    static let privateToYou = LocalizedStringResource(
        "people.private_to_you",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Reminder that what is on screen can only be seen by the engineering manager. Used beside the People title, beside a table heading and at the top of a person's panel."
    )

    /// Shown with a spinner while the People screen loads.
    static let loadingScreen = LocalizedStringResource(
        "people.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the People screen loads."
    )

    /// Shown when the People screen could not load.
    static let loadFailed = LocalizedStringResource(
        "people.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the People screen could not load."
    )

    /// Shown instead of the People screen to anyone who is not the engineering manager. Personal information is kept out of every other view.
    static let notPermitted = LocalizedStringResource(
        "people.error.not_permitted",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown instead of the People screen to anyone who is not the engineering manager. Personal information is kept out of every other view."
    )

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "people.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Name of a people figure: how many people are in the team. Shown above its number.
    static let metricTeamSize = LocalizedStringResource(
        "people.metric.team_size",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how many people are in the team. Shown above its number."
    )

    /// Name of a people figure: how much of the team's working time is available next sprint, after leave. Shown above its percentage.
    static let metricCapacityNextSprint = LocalizedStringResource(
        "people.metric.capacity_next_sprint",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how much of the team's working time is available next sprint, after leave. Shown above its percentage."
    )

    /// Name of a people figure: how many candidates are being interviewed. Shown above its number.
    static let metricHiring = LocalizedStringResource(
        "people.metric.hiring",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how many candidates are being interviewed. Shown above its number."
    )

    /// Name of a people figure: how many performance or probation reviews are due. Shown above its number.
    static let metricReviewsDue = LocalizedStringResource(
        "people.metric.reviews_due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how many performance or probation reviews are due. Shown above its number."
    )

    /// Name of a people figure: how many parts of the system only one person understands. Shown above its number.
    static let metricSinglePointsOfKnowledge = LocalizedStringResource(
        "people.metric.single_points_of_knowledge",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how many parts of the system only one person understands. Shown above its number."
    )

    /// Under the team size, and beside the hiring heading: how many jobs are not filled. %lld is the number.
    static func noteOpenRoles(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.open_roles",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the team size, and beside the hiring heading: how many jobs are not filled. %lld is the number."
        )
    }

    /// Under the capacity: why it is lower. %@ is the holiday, such as 'Christmas'.
    static func noteHoliday(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.holiday",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the capacity: why it is lower. %@ is the holiday, such as 'Christmas'."
        )
    }

    /// Under the hiring figure: it counts candidates at the interview stage.
    static let noteAtInterview = LocalizedStringResource(
        "people.note.at_interview",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the hiring figure: it counts candidates at the interview stage."
    )

    /// Under the reviews due: the kind of review and its date. The first %@ is the kind such as 'Probation', the second the date such as '21 Dec'.
    static func noteReview(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.review",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the reviews due: the kind of review and its date. The first %@ is the kind such as 'Probation', the second the date such as '21 Dec'."
        )
    }

    /// A kind of review: the one at the end of a new starter's probation period.
    static let reviewProbation = LocalizedStringResource(
        "people.review.probation",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A kind of review: the one at the end of a new starter's probation period."
    )

    /// Under a figure of zero.
    static let noteNone = LocalizedStringResource(
        "people.note.none",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a figure of zero."
    )

    /// Heading of the table of people in the team.
    static let sectionPeople = LocalizedStringResource(
        "people.section.people",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of people in the team."
    )

    /// Column heading: a person's name.
    static let columnName = LocalizedStringResource(
        "people.column.name",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a person's name."
    )

    /// Column heading: a person's job title.
    static let columnRole = LocalizedStringResource(
        "people.column.role",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a person's job title."
    )

    /// Column heading: the area a person knows best.
    static let columnSpecialism = LocalizedStringResource(
        "people.column.specialism",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the area a person knows best."
    )

    /// Column heading: what a person is working to get better at.
    static let columnGrowthGoal = LocalizedStringResource(
        "people.column.growth_goal",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: what a person is working to get better at."
    )

    /// Column heading: the date of the last one-to-one meeting.
    static let columnLastOneToOne = LocalizedStringResource(
        "people.column.last_one_to_one",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the date of the last one-to-one meeting."
    )

    /// Column heading: the next time off a person has booked.
    static let columnLeave = LocalizedStringResource(
        "people.column.leave",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the next time off a person has booked."
    )

    /// Shown when a person has no leave booked.
    static let leaveNone = LocalizedStringResource(
        "people.leave.none",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when a person has no leave booked."
    )

    /// A range of dates. The first %@ is the start, such as '22', the second the end, such as '31 Dec'.
    static func dateRange(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.date.range",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A range of dates. The first %@ is the start, such as '22', the second the end, such as '31 Dec'."
        )
    }

    /// Heading of the table of who could take over each critical role.
    static let sectionSuccession = LocalizedStringResource(
        "people.section.succession",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of who could take over each critical role."
    )

    /// Beside a heading: the names in this table are never shown to anyone else.
    static let metaSuccession = LocalizedStringResource(
        "people.meta.succession",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the names in this table are never shown to anyone else."
    )

    /// Column heading: a role the team cannot do without.
    static let columnCriticalRole = LocalizedStringResource(
        "people.column.critical_role",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a role the team cannot do without."
    )

    /// Column heading: the person who could take over the role.
    static let columnSuccessor = LocalizedStringResource(
        "people.column.successor",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the person who could take over the role."
    )

    /// Column heading: how long until the successor is ready.
    static let columnReady = LocalizedStringResource(
        "people.column.ready",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how long until the successor is ready."
    )

    /// Shown when nobody is named to take over a role.
    static let successorNone = LocalizedStringResource(
        "people.succession.none",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when nobody is named to take over a role."
    )

    /// Shown when a role has nobody ready to take it over.
    static let readyGap = LocalizedStringResource(
        "people.succession.gap",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when a role has nobody ready to take it over."
    )

    /// How long until a successor is ready. The first %lld is the least number of months, the second the most.
    static func readyRange(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.succession.ready_range",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "How long until a successor is ready. The first %lld is the least number of months, the second the most."
        )
    }

    /// Heading of the table of candidates at each stage of hiring.
    static let sectionHiring = LocalizedStringResource(
        "people.section.hiring",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of candidates at each stage of hiring."
    )

    /// Column heading: a stage of hiring.
    static let columnStage = LocalizedStringResource(
        "people.column.stage",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a stage of hiring."
    )

    /// Column heading: how many candidates are at a stage.
    static let columnCandidates = LocalizedStringResource(
        "people.column.candidates",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many candidates are at a stage."
    )

    /// A stage of hiring: the first check of a candidate.
    static let stageScreening = LocalizedStringResource(
        "people.stage.screening",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A stage of hiring: the first check of a candidate."
    )

    /// A stage of hiring: the candidate is being interviewed.
    static let stageInterview = LocalizedStringResource(
        "people.stage.interview",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A stage of hiring: the candidate is being interviewed."
    )

    /// A stage of hiring: the candidate has been offered the job.
    static let stageOffer = LocalizedStringResource(
        "people.stage.offer",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A stage of hiring: the candidate has been offered the job."
    )

    /// Beside a person's name. The first %@ is their job title, the second their GitHub handle without the @.
    static func recordSubtitle(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.record.subtitle",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside a person's name. The first %@ is their job title, the second their GitHub handle without the @."
        )
    }

    /// Shown with a spinner while a person's record loads.
    static let recordLoading = LocalizedStringResource(
        "people.record.loading",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while a person's record loads."
    )

    /// Shown when a person's record could not load.
    static let recordFailed = LocalizedStringResource(
        "people.record.error_load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when a person's record could not load."
    )

    /// Shown when the person is no longer in the team.
    static let recordGone = LocalizedStringResource(
        "people.record.error_not_found",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the person is no longer in the team."
    )

    /// Name of a figure on a person's page: how long they have been in the team.
    static let recordMetricInTheTeam = LocalizedStringResource(
        "people.record.metric.in_the_team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a figure on a person's page: how long they have been in the team."
    )

    /// Name of a figure on a person's page: the date their probation review is due.
    static let recordMetricProbationReview = LocalizedStringResource(
        "people.record.metric.probation_review",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a figure on a person's page: the date their probation review is due."
    )

    /// Name of a figure on a person's page: the date of the last one-to-one meeting.
    static let recordMetricLastOneToOne = LocalizedStringResource(
        "people.record.metric.last_one_to_one",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a figure on a person's page: the date of the last one-to-one meeting."
    )

    /// Name of a figure on a person's page: how many days of leave they have not used.
    static let recordMetricLeaveLeft = LocalizedStringResource(
        "people.record.metric.leave_left",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a figure on a person's page: how many days of leave they have not used."
    )

    /// A length of time in months. %lld is the number.
    static func valueMonths(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.record.value.months",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in months. %lld is the number."
        )
    }

    /// A length of time in days. %lld is the number.
    static func valueDays(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.record.value.days",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in days. %lld is the number."
        )
    }

    /// Under how long a person has been in the team. %@ is the month they joined, such as 'July'.
    static func noteJoined(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.joined",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under how long a person has been in the team. %@ is the month they joined, such as 'July'."
        )
    }

    /// Under the probation review date: the written review has not been started.
    static let noteWriteUpNotStarted = LocalizedStringResource(
        "people.note.write_up_not_started",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the probation review date: the written review has not been started."
    )

    /// Under the probation review date: the written review has been started.
    static let noteWriteUpStarted = LocalizedStringResource(
        "people.note.write_up_started",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the probation review date: the written review has been started."
    )

    /// Under a date: how long ago it was. %@ is a duration such as '3 weeks'.
    static func noteAgo(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.ago",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a date: how long ago it was. %@ is a duration such as '3 weeks'."
        )
    }

    /// Under the leave left: no leave is booked.
    static let noteNoLeaveBooked = LocalizedStringResource(
        "people.note.no_leave_booked",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the leave left: no leave is booked."
    )

    /// Under the leave left: how many days are already booked. %lld is the number.
    static func noteLeaveBooked(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.leave_booked",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the leave left: how many days are already booked. %lld is the number."
        )
    }

    /// Heading of the table of goals a person is working towards.
    static let sectionGrowthPlan = LocalizedStringResource(
        "people.section.growth_plan",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of goals a person is working towards."
    )

    /// Beside a heading: when the plan was agreed. %@ is a date such as '14 October'.
    static func metaGrowthPlan(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.meta.growth_plan",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside a heading: when the plan was agreed. %@ is a date such as '14 October'."
        )
    }

    /// Column heading: a goal.
    static let columnGoal = LocalizedStringResource(
        "people.column.goal",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a goal."
    )

    /// Column heading: the month a goal should be reached.
    static let columnBy = LocalizedStringResource(
        "people.column.by",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the month a goal should be reached."
    )

    /// Column heading: how a goal or a piece of work is going.
    static let columnStatus = LocalizedStringResource(
        "people.column.status",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how a goal or a piece of work is going."
    )

    /// Status of a goal: it is due now.
    static let goalDue = LocalizedStringResource(
        "people.goal.due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Status of a goal: it is due now."
    )

    /// Status of a goal: it is going as planned.
    static let goalOnTrack = LocalizedStringResource(
        "people.goal.on_track",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Status of a goal: it is going as planned."
    )

    /// Status of a goal: nothing has been done yet.
    static let goalNotStarted = LocalizedStringResource(
        "people.goal.not_started",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Status of a goal: nothing has been done yet."
    )

    /// Status of a goal: it has been reached.
    static let goalDone = LocalizedStringResource(
        "people.goal.done",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Status of a goal: it has been reached."
    )

    /// Heading of the table of notes from one-to-one meetings.
    static let sectionNotes = LocalizedStringResource(
        "people.section.notes",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of notes from one-to-one meetings."
    )

    /// Beside a heading: these notes are private.
    static let metaNotes = LocalizedStringResource(
        "people.meta.notes",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: these notes are private."
    )

    /// Column heading: a note.
    static let columnNote = LocalizedStringResource(
        "people.column.note",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a note."
    )

    /// Column heading: a date.
    static let columnDate = LocalizedStringResource(
        "people.column.date",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a date."
    )

    /// Heading of the table of what a person is working on now.
    static let sectionWork = LocalizedStringResource(
        "people.section.work",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of what a person is working on now."
    )

    /// Beside a heading: where the list comes from.
    static let metaWork = LocalizedStringResource(
        "people.meta.work",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: where the list comes from."
    )

    /// Column heading: a piece of work.
    static let columnItem = LocalizedStringResource(
        "people.column.item",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a piece of work."
    )

    /// Status of a piece of work: someone is working on it.
    static let workInProgress = LocalizedStringResource(
        "people.work.in_progress",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Status of a piece of work: someone is working on it."
    )

    /// Status of a piece of work: it is waiting for something. %@ is how long, such as '3 days'.
    static func workWaiting(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.work.waiting",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Status of a piece of work: it is waiting for something. %@ is how long, such as '3 days'."
        )
    }

    /// Title of the panel beside a person's page. %@ is their first name.
    static func panelTitle(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.panel.title",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Title of the panel beside a person's page. %@ is their first name."
        )
    }

    /// Label of a line of detail: the area the person knows best.
    static let factSpecialism = LocalizedStringResource(
        "people.fact.specialism",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the area the person knows best."
    )

    /// Label of a line of detail: other areas the person knows.
    static let factAlsoKnows = LocalizedStringResource(
        "people.fact.also_knows",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: other areas the person knows."
    )

    /// Label of a line of detail: when the person is next on call.
    static let factOnCall = LocalizedStringResource(
        "people.fact.on_call",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: when the person is next on call."
    )

    /// Label of a line of detail: whether the person is named to take over a critical role.
    static let factSuccession = LocalizedStringResource(
        "people.fact.succession",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: whether the person is named to take over a critical role."
    )

    /// The person is on call from a date. %@ is the date such as '21 December'.
    static func onCallFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.fact.on_call_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "The person is on call from a date. %@ is the date such as '21 December'."
        )
    }

    /// The person is not named to take over any critical role.
    static let successionNotNamed = LocalizedStringResource(
        "people.fact.succession_not_named",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The person is not named to take over any critical role."
    )

    /// The person is named to take over a critical role. %@ is the role such as 'Platform technical lead'.
    static func successionSuccessor(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.fact.succession_successor",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "The person is named to take over a critical role. %@ is the role such as 'Platform technical lead'."
        )
    }

    /// Heading of the list of things the manager has agreed to do for a person.
    static let sectionOpenActions = LocalizedStringResource(
        "people.section.open_actions",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the list of things the manager has agreed to do for a person."
    )

    /// An open action with its date. The first %@ is what to do, the second the date such as '21 Dec'.
    static func actionLine(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.action.line",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "An open action with its date. The first %@ is what to do, the second the date such as '21 Dec'."
        )
    }

    /// Short description beside the People title for the Head of Engineering: only totals are shown.
    static let subtitleRollup = LocalizedStringResource(
        "people.subtitle.rollup",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the People title for the Head of Engineering: only totals are shown."
    )

    /// Name of a people figure: how many engineers there are across teams. Shown above its number.
    static let metricEngineers = LocalizedStringResource(
        "people.metric.engineers",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how many engineers there are across teams. Shown above its number."
    )

    /// Name of a people figure: how much of normal capacity is available over the next two weeks. Shown above its percentage.
    static let metricCapacityNextFortnight = LocalizedStringResource(
        "people.metric.capacity_next_fortnight",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how much of normal capacity is available over the next two weeks. Shown above its percentage."
    )

    /// Name of a people figure: how many candidates are in the hiring pipeline across teams. Shown above its number.
    static let metricCandidates = LocalizedStringResource(
        "people.metric.candidates",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how many candidates are in the hiring pipeline across teams. Shown above its number."
    )

    /// Name of a people figure: how many critical roles have no successor named. Shown above its number.
    static let metricSuccessionGaps = LocalizedStringResource(
        "people.metric.succession_gaps",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a people figure: how many critical roles have no successor named. Shown above its number."
    )

    /// Under the candidates figure: how many have been made an offer. %lld is the number.
    static func noteAtOffer(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.at_offer",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the candidates figure: how many have been made an offer. %lld is the number."
        )
    }

    /// Under the capacity figure for all teams: how many teams it covers. %lld is the number.
    static func noteCapacityTeams(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.capacity_teams",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the capacity figure for all teams: how many teams it covers. %lld is the number."
        )
    }

    /// Under the succession gaps figure: how many teams have a gap. %lld is the number.
    static func noteAcrossTeams(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "people.note.across_teams",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the succession gaps figure: how many teams have a gap. %lld is the number."
        )
    }

    /// Heading of the table of teams with their size and skills.
    static let sectionTeams = LocalizedStringResource(
        "people.section.teams",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of teams with their size and skills."
    )

    /// Beside a heading: the table shows how many people are in a team and what they know.
    static let metaHeadcountAndSkills = LocalizedStringResource(
        "people.meta.headcount_and_skills",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the table shows how many people are in a team and what they know."
    )

    /// Column heading: a team.
    static let columnTeam = LocalizedStringResource(
        "people.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team."
    )

    /// Column heading: how many people are in a team.
    static let columnSize = LocalizedStringResource(
        "people.column.size",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many people are in a team."
    )

    /// Column heading: how many jobs in a team are not filled.
    static let columnOpenRoles = LocalizedStringResource(
        "people.column.open_roles",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many jobs in a team are not filled."
    )

    /// Column heading: the areas a team knows best.
    static let columnSpecialisms = LocalizedStringResource(
        "people.column.specialisms",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the areas a team knows best."
    )

    /// Column heading: how much of normal capacity a team has next fortnight.
    static let columnCapacity = LocalizedStringResource(
        "people.column.capacity",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how much of normal capacity a team has next fortnight."
    )

    /// Heading of the table of teams with critical roles that have no successor.
    static let sectionGaps = LocalizedStringResource(
        "people.section.gaps",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of teams with critical roles that have no successor."
    )

    /// Beside a heading: the table never shows names, candidates or notes.
    static let metaNoNames = LocalizedStringResource(
        "people.meta.no_names",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the table never shows names, candidates or notes."
    )

    /// Column heading: how many of a team's critical roles have no successor named.
    static let columnCriticalRolesWithoutSuccessor = LocalizedStringResource(
        "people.column.critical_roles_without_successor",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many of a team's critical roles have no successor named."
    )

    /// Button in the side panel that opens the form for a new action on the viewer's own list.
    static let addAction = LocalizedStringResource(
        "people.panel.add_action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button in the side panel that opens the form for a new action on the viewer's own list."
    )

}
