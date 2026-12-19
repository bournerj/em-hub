import Foundation

/// Every piece of user-visible text in GoalsUI, as a typed key into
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
enum GoalsStrings {

    /// Title of the Goals screen, at the top of the window.
    static let title = LocalizedStringResource(
        "goals.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Goals screen, at the top of the window."
    )

    /// Short description beside the Goals title for an engineering manager. %@ is the quarter such as 'Q4 2026'.
    static func subtitlePeriod(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "goals.subtitle.period",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Short description beside the Goals title for an engineering manager. %@ is the quarter such as 'Q4 2026'."
        )
    }

    /// Short description beside the Goals title for the Head of Engineering: team objectives are grouped under company objectives.
    static let subtitleLadder = LocalizedStringResource(
        "goals.subtitle.ladder",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the Goals title for the Head of Engineering: team objectives are grouped under company objectives."
    )

    /// A quarter of the year. The first %lld is the quarter number, the second the year without a thousands separator, such as 'Q4 2026'.
    static func quarter(_ a: Int, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "goals.period.quarter",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A quarter of the year. The first %lld is the quarter number, the second the year without a thousands separator, such as 'Q4 2026'."
        )
    }

    /// Shown with a spinner while the Goals screen loads.
    static let loadingScreen = LocalizedStringResource(
        "goals.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the Goals screen loads."
    )

    /// Shown when the Goals screen could not load.
    static let loadFailed = LocalizedStringResource(
        "goals.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the Goals screen could not load."
    )

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "goals.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Shown when there are no objectives this quarter.
    static let noGoals = LocalizedStringResource(
        "goals.empty.goals",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when there are no objectives this quarter."
    )

    /// Under an objective's title: the company objective it contributes to. %@ is that objective's title.
    static func feeds(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "goals.objective.feeds",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under an objective's title: the company objective it contributes to. %@ is that objective's title."
        )
    }

    /// An objective's progress and status. The first %@ is the percentage such as '72%', the second the status such as 'On track'.
    static func statusLine(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "goals.objective.status_line",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "An objective's progress and status. The first %@ is the percentage such as '72%', the second the status such as 'On track'."
        )
    }

    /// Status of an objective: it is going as planned.
    static let statusOnTrack = LocalizedStringResource(
        "goals.status.on_track",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Status of an objective: it is going as planned."
    )

    /// Status of an objective: it may be missed.
    static let statusAtRisk = LocalizedStringResource(
        "goals.status.at_risk",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Status of an objective: it may be missed."
    )

    /// Status of an objective: it will be missed unless something changes.
    static let statusOffTrack = LocalizedStringResource(
        "goals.status.off_track",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Status of an objective: it will be missed unless something changes."
    )

    /// Beside a company objective's heading: the average progress of its team objectives. %@ is a percentage such as '64%'.
    static func overall(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "goals.group.overall",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside a company objective's heading: the average progress of its team objectives. %@ is a percentage such as '64%'."
        )
    }

    /// Column heading: a team's objective.
    static let columnTeamObjective = LocalizedStringResource(
        "goals.column.team_objective",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team's objective."
    )

    /// Column heading: the team an objective belongs to.
    static let columnTeam = LocalizedStringResource(
        "goals.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the team an objective belongs to."
    )

    /// Column heading: how far an objective has got, as a percentage.
    static let columnProgress = LocalizedStringResource(
        "goals.column.progress",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how far an objective has got, as a percentage."
    )

    /// Column heading: how an objective is going.
    static let columnStatus = LocalizedStringResource(
        "goals.column.status",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how an objective is going."
    )

    /// The value of a key result that has been completed.
    static let valueDone = LocalizedStringResource(
        "goals.value.done",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The value of a key result that has been completed."
    )

    /// The value of a key result that has not happened yet.
    static let valueNotYet = LocalizedStringResource(
        "goals.value.not_yet",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The value of a key result that has not happened yet."
    )

    /// The value of a key result counted in parts. The first %lld is how many are done, the second the total, such as '12 of 14'.
    static func valueFraction(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "goals.value.fraction",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "The value of a key result counted in parts. The first %lld is how many are done, the second the total, such as '12 of 14'."
        )
    }

    /// The value of a key result counted weekly. %@ is the number such as '8'.
    static func valuePerWeek(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "goals.value.per_week",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "The value of a key result counted weekly. %@ is the number such as '8'."
        )
    }

}
