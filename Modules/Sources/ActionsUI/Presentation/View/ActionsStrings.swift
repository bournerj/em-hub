import Foundation

/// Every piece of user-visible text in ActionsUI, as a typed key into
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
enum ActionsStrings {

    /// Title of the My actions screen, at the top of the window.
    static let title = LocalizedStringResource(
        "actions.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the My actions screen, at the top of the window."
    )

    /// Column heading: the button that changes a finished action.
    static let columnChange = LocalizedStringResource(
        "actions.column.change",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the button that changes a finished action."
    )

    /// Button on a finished action that makes it open again.
    static let reopen = LocalizedStringResource(
        "actions.action.reopen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button on a finished action that makes it open again."
    )

    /// Spoken label of the Reopen button on a finished action. %@ is the action's title.
    static func reopenLabel(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "actions.action.reopen_label",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken label of the Reopen button on a finished action. %@ is the action's title."
        )
    }

    /// Shown when making a finished action open again did not work. %@ is the action's title.
    static func reopenFailed(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "actions.error.reopen_failed",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Shown when making a finished action open again did not work. %@ is the action's title."
        )
    }

    /// Said by the screen reader after a finished action is opened again. %@ is the action's title.
    static func reopened(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "actions.announce.reopened",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Said by the screen reader after a finished action is opened again. %@ is the action's title."
        )
    }

    /// Heading of the table of actions already marked done.
    static let sectionDone = LocalizedStringResource(
        "actions.section.done",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of actions already marked done."
    )

    /// Beside a heading: the actions finished most recently come first.
    static let metaMostRecentFirst = LocalizedStringResource(
        "actions.meta.most_recent_first",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the actions finished most recently come first."
    )

    /// Column heading: when an action was marked done.
    static let columnDone = LocalizedStringResource(
        "actions.column.done",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: when an action was marked done."
    )

    /// Short description beside the title for an engineering manager: things they have promised to do.
    static let subtitleManager = LocalizedStringResource(
        "actions.subtitle.manager",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the title for an engineering manager: things they have promised to do."
    )

    /// Short description beside the title for the Head of Engineering: their own list.
    static let subtitleHead = LocalizedStringResource(
        "actions.subtitle.head",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the title for the Head of Engineering: their own list."
    )

    /// Shown with a spinner while the My actions screen loads.
    static let loadingScreen = LocalizedStringResource(
        "actions.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the My actions screen loads."
    )

    /// Shown when the My actions screen could not load.
    static let loadFailed = LocalizedStringResource(
        "actions.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the My actions screen could not load."
    )

    /// Shown when marking an action done did not work. %@ is the action's title.
    static func completeFailed(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "actions.error.complete_failed",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Shown when marking an action done did not work. %@ is the action's title."
        )
    }

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "actions.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Shown when there are no open actions.
    static let noActions = LocalizedStringResource(
        "actions.empty.actions",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when there are no open actions."
    )

    /// Heading of the actions due today or already late.
    static let groupToday = LocalizedStringResource(
        "actions.group.today",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the actions due today or already late."
    )

    /// Heading of the actions due in the next seven days.
    static let groupThisWeek = LocalizedStringResource(
        "actions.group.this_week",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the actions due in the next seven days."
    )

    /// Heading of the actions due later than a week from now.
    static let groupLater = LocalizedStringResource(
        "actions.group.later",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the actions due later than a week from now."
    )

    /// Heading of the Head of Engineering's table of open actions.
    static let sectionOpen = LocalizedStringResource(
        "actions.section.open",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the Head of Engineering's table of open actions."
    )

    /// Beside a heading: the actions due soonest come first.
    static let metaSoonestFirst = LocalizedStringResource(
        "actions.meta.soonest_first",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the actions due soonest come first."
    )

    /// Column heading: something to do.
    static let columnAction = LocalizedStringResource(
        "actions.column.action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: something to do."
    )

    /// Column heading: where an action came from.
    static let columnFrom = LocalizedStringResource(
        "actions.column.from",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: where an action came from."
    )

    /// Column heading: when an action is due.
    static let columnDue = LocalizedStringResource(
        "actions.column.due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: when an action is due."
    )

    /// Where an action came from: an engineering manager handed it up.
    static let sourceEscalation = LocalizedStringResource(
        "actions.source.escalation",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: an engineering manager handed it up."
    )

    /// Where an action came from: the Engineering area.
    static let sourceEngineering = LocalizedStringResource(
        "actions.source.engineering",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: the Engineering area."
    )

    /// Where an action came from: the Delivery area.
    static let sourceDelivery = LocalizedStringResource(
        "actions.source.delivery",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: the Delivery area."
    )

    /// Where an action came from: the Service area.
    static let sourceService = LocalizedStringResource(
        "actions.source.service",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: the Service area."
    )

    /// Where an action came from: the Security area.
    static let sourceSecurity = LocalizedStringResource(
        "actions.source.security",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: the Security area."
    )

    /// Where an action came from: the Finance area.
    static let sourceFinance = LocalizedStringResource(
        "actions.source.finance",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: the Finance area."
    )

    /// Where an action came from: the People area.
    static let sourcePeople = LocalizedStringResource(
        "actions.source.people",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: the People area."
    )

    /// Where an action came from: the Goals area.
    static let sourceGoals = LocalizedStringResource(
        "actions.source.goals",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: the Goals area."
    )

    /// Where an action came from: the Risks and decisions area.
    static let sourceRisks = LocalizedStringResource(
        "actions.source.risks",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Where an action came from: the Risks and decisions area."
    )

    /// An action is due today.
    static let dueToday = LocalizedStringResource(
        "actions.due.today",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "An action is due today."
    )

    /// An action is late. %@ is how late, such as '2 days'.
    static func dueOverdue(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "actions.due.overdue",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "An action is late. %@ is how late, such as '2 days'."
        )
    }

    /// Spoken label of the circle beside an action that marks it done. %@ is the action's title.
    static func completeLabel(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "actions.action.complete_label",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken label of the circle beside an action that marks it done. %@ is the action's title."
        )
    }

    /// Said by the screen reader after an action is marked done. %@ is the action's title.
    static func completed(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "actions.announce.completed",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Said by the screen reader after an action is marked done. %@ is the action's title."
        )
    }

    /// Title of the form for a new action, its main button, and the spoken label of the plus button that opens it.
    static let add = LocalizedStringResource(
        "actions.add.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the form for a new action, its main button, and the spoken label of the plus button that opens it."
    )

    /// Button that closes the form for a new action without adding it.
    static let addCancel = LocalizedStringResource(
        "actions.add.cancel",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that closes the form for a new action without adding it."
    )

    /// Label of the field for what needs doing, in the form for a new action.
    static let addTitleField = LocalizedStringResource(
        "actions.add.field_action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of the field for what needs doing, in the form for a new action."
    )

    /// Hint inside the empty field for what needs doing.
    static let addTitlePrompt = LocalizedStringResource(
        "actions.add.prompt_action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint inside the empty field for what needs doing."
    )

    /// Shown when somebody adds an action without saying what needs doing.
    static let addTitleMissing = LocalizedStringResource(
        "actions.add.error_action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when somebody adds an action without saying what needs doing."
    )

    /// Label of the menu for the part of the app a new action is about.
    static let addAreaField = LocalizedStringResource(
        "actions.add.field_area",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of the menu for the part of the app a new action is about."
    )

    /// Shown in the area menu until an area is chosen.
    static let addAreaPrompt = LocalizedStringResource(
        "actions.add.prompt_area",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown in the area menu until an area is chosen."
    )

    /// Shown when somebody adds an action without choosing an area.
    static let addAreaMissing = LocalizedStringResource(
        "actions.add.error_area",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when somebody adds an action without choosing an area."
    )

    /// Label of the field for the day a new action is due.
    static let addDueField = LocalizedStringResource(
        "actions.add.field_due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of the field for the day a new action is due."
    )

    /// Shown when saving a new action did not work.
    static let addFailed = LocalizedStringResource(
        "actions.add.error_save",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when saving a new action did not work."
    )

    /// Said by the screen reader after an action is added. %@ is the action's title.
    static func added(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "actions.announce.added",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Said by the screen reader after an action is added. %@ is the action's title."
        )
    }

}
