import Foundation

/// Every piece of user-visible text in RisksUI, as a typed key into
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
enum RisksStrings {

    /// Title of the Risks and decisions screen, at the top of the window.
    static let title = LocalizedStringResource(
        "risks.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Risks and decisions screen, at the top of the window."
    )

    /// Heading in a risk's panel above the choice of how serious it is.
    static let sectionLevel = LocalizedStringResource(
        "risks.section.level",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading in a risk's panel above the choice of how serious it is."
    )

    /// Heading in a risk's panel above the box for adding a step to what is being done.
    static let sectionAddStep = LocalizedStringResource(
        "risks.section.add_step",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading in a risk's panel above the box for adding a step to what is being done."
    )

    /// Hint inside the box for typing a new step to what is being done about a risk.
    static let addStepField = LocalizedStringResource(
        "risks.panel.add_step_field",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint inside the box for typing a new step to what is being done about a risk."
    )

    /// Button in a risk's panel for the Head of Engineering to say they have seen the risk.
    static let acknowledge = LocalizedStringResource(
        "risks.action.acknowledge",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button in a risk's panel for the Head of Engineering to say they have seen the risk."
    )

    /// Shown when changing how serious a risk is did not work. %@ is the risk's title.
    static func changeLevelFailed(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.error.change_level_failed",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Shown when changing how serious a risk is did not work. %@ is the risk's title."
        )
    }

    /// Shown when adding a step to a risk did not work. %@ is the risk's title.
    static func addStepFailed(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.error.add_step_failed",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Shown when adding a step to a risk did not work. %@ is the risk's title."
        )
    }

    /// Shown when acknowledging a risk did not work. %@ is the risk's title.
    static func acknowledgeFailed(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.error.acknowledge_failed",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Shown when acknowledging a risk did not work. %@ is the risk's title."
        )
    }

    /// Said by the screen reader after a risk's level changes. The first %@ is the risk's title, the second the new level such as 'High'.
    static func levelChanged(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.announce.level_changed",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Said by the screen reader after a risk's level changes. The first %@ is the risk's title, the second the new level such as 'High'."
        )
    }

    /// Said by the screen reader after a step is added to a risk. %@ is the risk's title.
    static func stepAdded(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.announce.step_added",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Said by the screen reader after a step is added to a risk. %@ is the risk's title."
        )
    }

    /// Said by the screen reader after the Head of Engineering acknowledges a risk. %@ is the risk's title.
    static func acknowledgedAnnounce(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.announce.acknowledged",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Said by the screen reader after the Head of Engineering acknowledges a risk. %@ is the risk's title."
        )
    }

    /// Short description beside the title for an engineering manager: the screen is their team's log.
    static let subtitleTeam = LocalizedStringResource(
        "risks.subtitle.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the title for an engineering manager: the screen is their team's log."
    )

    /// Short description beside the title for the Head of Engineering: only shared items appear.
    static let subtitleShared = LocalizedStringResource(
        "risks.subtitle.shared",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the title for the Head of Engineering: only shared items appear."
    )

    /// Shown with a spinner while the Risks and decisions screen loads.
    static let loadingScreen = LocalizedStringResource(
        "risks.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the Risks and decisions screen loads."
    )

    /// Shown when the Risks and decisions screen could not load.
    static let loadFailed = LocalizedStringResource(
        "risks.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the Risks and decisions screen could not load."
    )

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "risks.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Heading of the table of risks the team has open.
    static let sectionOpenRisks = LocalizedStringResource(
        "risks.section.open_risks",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of risks the team has open."
    )

    /// Heading of the table of risks that were escalated or shared with the Head of Engineering.
    static let sectionSharedRisks = LocalizedStringResource(
        "risks.section.shared_risks",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of risks that were escalated or shared with the Head of Engineering."
    )

    /// Beside a heading: the most serious risks come first.
    static let metaHighestFirst = LocalizedStringResource(
        "risks.meta.highest_first",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the most serious risks come first."
    )

    /// Heading of the table of decisions the team has made.
    static let sectionDecisions = LocalizedStringResource(
        "risks.section.decisions",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of decisions the team has made."
    )

    /// Beside a heading: the most recent decisions come first.
    static let metaNewestFirst = LocalizedStringResource(
        "risks.meta.newest_first",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the most recent decisions come first."
    )

    /// Beside a heading: decisions from every team are listed.
    static let metaAcrossTeams = LocalizedStringResource(
        "risks.meta.across_teams",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: decisions from every team are listed."
    )

    /// Column heading: a risk.
    static let columnRisk = LocalizedStringResource(
        "risks.column.risk",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a risk."
    )

    /// Column heading: how serious a risk is.
    static let columnLevel = LocalizedStringResource(
        "risks.column.level",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how serious a risk is."
    )

    /// Column heading: who is responsible for a risk.
    static let columnOwner = LocalizedStringResource(
        "risks.column.owner",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: who is responsible for a risk."
    )

    /// Column heading: the date a risk will next be reviewed.
    static let columnReview = LocalizedStringResource(
        "risks.column.review",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the date a risk will next be reviewed."
    )

    /// Column heading: whether the Head of Engineering can see a risk.
    static let columnSharedWithHoE = LocalizedStringResource(
        "risks.column.shared_with_hoe",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: whether the Head of Engineering can see a risk."
    )

    /// Column heading: the team or teams something belongs to.
    static let columnTeam = LocalizedStringResource(
        "risks.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the team or teams something belongs to."
    )

    /// Column heading: a decision.
    static let columnDecision = LocalizedStringResource(
        "risks.column.decision",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a decision."
    )

    /// Column heading: the reason for a decision.
    static let columnWhy = LocalizedStringResource(
        "risks.column.why",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the reason for a decision."
    )

    /// Column heading: the date a decision was made.
    static let columnDate = LocalizedStringResource(
        "risks.column.date",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the date a decision was made."
    )

    /// How serious a risk is: the worst level.
    static let levelHigh = LocalizedStringResource(
        "risks.level.high",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How serious a risk is: the worst level."
    )

    /// How serious a risk is: the middle level.
    static let levelMedium = LocalizedStringResource(
        "risks.level.medium",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How serious a risk is: the middle level."
    )

    /// How serious a risk is: the mildest level.
    static let levelLow = LocalizedStringResource(
        "risks.level.low",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How serious a risk is: the mildest level."
    )

    /// The risk has been handed to the Head of Engineering to act on.
    static let sharingEscalated = LocalizedStringResource(
        "risks.sharing.escalated",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The risk has been handed to the Head of Engineering to act on."
    )

    /// The risk is visible to the Head of Engineering, who is not asked to act.
    static let sharingShared = LocalizedStringResource(
        "risks.sharing.shared",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The risk is visible to the Head of Engineering, who is not asked to act."
    )

    /// The risk is not shared with the Head of Engineering.
    static let sharingNo = LocalizedStringResource(
        "risks.sharing.no",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The risk is not shared with the Head of Engineering."
    )

    /// A decision applies to every team.
    static let teamsAll = LocalizedStringResource(
        "risks.teams.all",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A decision applies to every team."
    )

    /// Shown when there are no open risks.
    static let noRisks = LocalizedStringResource(
        "risks.empty.risks",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when there are no open risks."
    )

    /// Shown when no decisions have been logged.
    static let noDecisions = LocalizedStringResource(
        "risks.empty.decisions",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when no decisions have been logged."
    )

    /// Small line at the top of the risk panel for a risk that is not shared. %@ is the level such as 'High'.
    static func panelEyebrow(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.panel.eyebrow",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Small line at the top of the risk panel for a risk that is not shared. %@ is the level such as 'High'."
        )
    }

    /// Small line at the top of the risk panel for a shared risk. The first %@ is the level such as 'High', the second how it is shared, such as 'Escalated'.
    static func panelEyebrowShared(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.panel.eyebrow_shared",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Small line at the top of the risk panel for a shared risk. The first %@ is the level such as 'High', the second how it is shared, such as 'Escalated'."
        )
    }

    /// Label of a line of detail: who is responsible for the risk.
    static let factOwner = LocalizedStringResource(
        "risks.fact.owner",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: who is responsible for the risk."
    )

    /// Label of a line of detail: the day the risk was raised.
    static let factRaised = LocalizedStringResource(
        "risks.fact.raised",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the day the risk was raised."
    )

    /// Label of a line of detail: the day the risk will next be reviewed.
    static let factReview = LocalizedStringResource(
        "risks.fact.review",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the day the risk will next be reviewed."
    )

    /// Label of a line of detail: the service the risk is about.
    static let factService = LocalizedStringResource(
        "risks.fact.service",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the service the risk is about."
    )

    /// Heading of the list of what is being done about a risk.
    static let sectionMitigation = LocalizedStringResource(
        "risks.section.mitigation",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the list of what is being done about a risk."
    )

    /// A line in the mitigation list: the Head of Engineering has seen the risk. %@ is the date such as '16 December'.
    static func acknowledged(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "risks.mitigation.acknowledged",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A line in the mitigation list: the Head of Engineering has seen the risk. %@ is the date such as '16 December'."
        )
    }

    /// Button in the side panel that opens the form for a new action on the viewer's own list.
    static let addAction = LocalizedStringResource(
        "risks.panel.add_action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button in the side panel that opens the form for a new action on the viewer's own list."
    )

}
