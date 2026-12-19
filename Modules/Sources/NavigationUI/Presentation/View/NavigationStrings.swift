import Foundation

/// Every piece of user-visible text in NavigationUI, as a typed key into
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
enum NavigationStrings {

    /// Name of the 'Today' area in the sidebar. Also the title of its screen.
    static let areaToday = LocalizedStringResource(
        "nav.area.today",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Today' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'My actions' area in the sidebar. Also the title of its screen.
    static let areaMyActions = LocalizedStringResource(
        "nav.area.myActions",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'My actions' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'Engineering' area in the sidebar. Also the title of its screen.
    static let areaEngineering = LocalizedStringResource(
        "nav.area.engineering",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Engineering' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'Delivery' area in the sidebar. Also the title of its screen.
    static let areaDelivery = LocalizedStringResource(
        "nav.area.delivery",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Delivery' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'Service' area in the sidebar. Also the title of its screen.
    static let areaService = LocalizedStringResource(
        "nav.area.service",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Service' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'Security' area in the sidebar. Also the title of its screen.
    static let areaSecurity = LocalizedStringResource(
        "nav.area.security",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Security' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'Finance' area in the sidebar. Also the title of its screen.
    static let areaFinance = LocalizedStringResource(
        "nav.area.finance",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Finance' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'People' area in the sidebar. Also the title of its screen.
    static let areaPeople = LocalizedStringResource(
        "nav.area.people",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'People' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'Goals' area in the sidebar. Also the title of its screen.
    static let areaGoals = LocalizedStringResource(
        "nav.area.goals",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Goals' area in the sidebar. Also the title of its screen."
    )

    /// Name of the 'Risks and decisions' area in the sidebar. Also the title of its screen.
    static let areaRisks = LocalizedStringResource(
        "nav.area.risks",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Risks and decisions' area in the sidebar. Also the title of its screen."
    )

    /// Button on the sign-in screen that erases all the test data and starts again.
    static let resetButton = LocalizedStringResource(
        "nav.reset.button",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button on the sign-in screen that erases all the test data and starts again."
    )

    /// Title of the question that asks the person to confirm erasing the test data.
    static let resetTitle = LocalizedStringResource(
        "nav.reset.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the question that asks the person to confirm erasing the test data."
    )

    /// Explains what resetting the test data does, shown under the confirmation question.
    static let resetMessage = LocalizedStringResource(
        "nav.reset.message",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Explains what resetting the test data does, shown under the confirmation question."
    )

    /// The button that confirms erasing the test data.
    static let resetConfirm = LocalizedStringResource(
        "nav.reset.confirm",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The button that confirms erasing the test data."
    )

    /// Spoken and shown while the test data is being erased.
    static let resetInProgress = LocalizedStringResource(
        "nav.reset.in_progress",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken and shown while the test data is being erased."
    )

    /// Read aloud once the test data has been erased and the sign-in screen is back.
    static let resetDone = LocalizedStringResource(
        "nav.reset.done",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Read aloud once the test data has been erased and the sign-in screen is back."
    )

    /// Button at the foot of the sidebar that signs out so someone else can sign in.
    static let switchAccount = LocalizedStringResource(
        "nav.footer.switch_account",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button at the foot of the sidebar that signs out so someone else can sign in."
    )

    /// Title of the sign-in screen.
    static let signInTitle = LocalizedStringResource(
        "nav.sign_in.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the sign-in screen."
    )

    /// Explains the sign-in screen: the accounts are made up for trying the app.
    static let signInIntro = LocalizedStringResource(
        "nav.sign_in.intro",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Explains the sign-in screen: the accounts are made up for trying the app."
    )

    /// Heading of the group of engineering manager accounts on the sign-in screen.
    static let signInManagers = LocalizedStringResource(
        "nav.sign_in.managers",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the group of engineering manager accounts on the sign-in screen."
    )

    /// Heading of the group holding the Head of Engineering account on the sign-in screen.
    static let signInHead = LocalizedStringResource(
        "nav.sign_in.head",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the group holding the Head of Engineering account on the sign-in screen."
    )

    /// Spoken and shown while the list of accounts loads.
    static let signInLoading = LocalizedStringResource(
        "nav.sign_in.loading",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken and shown while the list of accounts loads."
    )

    /// Shown when the list of accounts could not be loaded.
    static let signInFailed = LocalizedStringResource(
        "nav.sign_in.failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the list of accounts could not be loaded."
    )

    /// Button that loads the list of accounts again.
    static let signInTryAgain = LocalizedStringResource(
        "nav.sign_in.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that loads the list of accounts again."
    )

    /// Shown when signing in did not work and can be tried again.
    static let signInError = LocalizedStringResource(
        "nav.sign_in.error",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when signing in did not work and can be tried again."
    )

    /// Read aloud once someone has signed in. %@ is their name.
    static func signInAnnouncement(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "nav.sign_in.announcement",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Read aloud once someone has signed in. %@ is their name."
        )
    }

    /// Heading of the sidebar group that holds the six areas of the organisation.
    static let sectionAreas = LocalizedStringResource(
        "nav.section.areas",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the sidebar group that holds the six areas of the organisation."
    )

    /// Heading of the sidebar group that holds goals, risks and decisions.
    static let sectionPlanning = LocalizedStringResource(
        "nav.section.planning",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the sidebar group that holds goals, risks and decisions."
    )

    /// Shown on a screen that has been designed but not built yet.
    static let placeholderMessage = LocalizedStringResource(
        "nav.placeholder.message",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown on a screen that has been designed but not built yet."
    )

    /// Under the signed-in person's name at the foot of the sidebar, for an engineering manager. %@ is the name of their team.
    static func footerEngineeringManager(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "nav.footer.engineering_manager",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the signed-in person's name at the foot of the sidebar, for an engineering manager. %@ is the name of their team."
        )
    }

    /// Under the signed-in person's name at the foot of the sidebar, for the Head of Engineering. %lld is how many teams they oversee.
    static func footerHeadOfEngineering(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "nav.footer.head_of_engineering",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the signed-in person's name at the foot of the sidebar, for the Head of Engineering. %lld is how many teams they oversee."
        )
    }

}
