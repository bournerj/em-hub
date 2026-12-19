import Foundation

/// Every piece of user-visible text in DesignSystem, as a typed key into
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
enum DSStrings {

    /// Spoken before a status that is good, such as 'Good, lead time improving'. Also read for the green tick.
    static let statusGood = LocalizedStringResource(
        "ds.status.good",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken before a status that is good, such as 'Good, lead time improving'. Also read for the green tick."
    )

    /// Spoken before a status that needs attention, such as 'Needs attention, certificate expires in 3 days'.
    static let statusWarn = LocalizedStringResource(
        "ds.status.warn",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken before a status that needs attention, such as 'Needs attention, certificate expires in 3 days'."
    )

    /// Spoken before a status that is urgent, such as 'Urgent, 2 SLAs due today'.
    static let statusBad = LocalizedStringResource(
        "ds.status.bad",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken before a status that is urgent, such as 'Urgent, 2 SLAs due today'."
    )

    /// What VoiceOver reads for a status: the first %@ is Good, Needs attention or Urgent, the second %@ is the status text.
    static func statusSpoken(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.status.spoken",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What VoiceOver reads for a status: the first %@ is Good, Needs attention or Urgent, the second %@ is the status text."
        )
    }

    /// Shown next to a small spinner while a figure is loading. One or two words.
    static let loading = LocalizedStringResource(
        "ds.loading.generic",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown next to a small spinner while a figure is loading. One or two words."
    )

    /// What VoiceOver reads for a figure that is still loading. %@ is the figure's name, such as 'Engineering'.
    static func statLoadingSpoken(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.stat.loading_spoken",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What VoiceOver reads for a figure that is still loading. %@ is the figure's name, such as 'Engineering'."
        )
    }

    /// What VoiceOver reads for a figure. The first %@ is its name, such as 'Engineering', the second is its value, such as '1.8 days'.
    static func statSpoken(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.stat.spoken",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What VoiceOver reads for a figure. The first %@ is its name, such as 'Engineering', the second is its value, such as '1.8 days'."
        )
    }

    /// VoiceOver label for the button that closes the detail panel. The button shows only an X.
    static let panelClose = LocalizedStringResource(
        "ds.panel.close",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "VoiceOver label for the button that closes the detail panel. The button shows only an X."
    )

    /// Spoken by VoiceOver for a button whose action is running, after its name.
    static let inProgress = LocalizedStringResource(
        "ds.action.in_progress",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Spoken by VoiceOver for a button whose action is running, after its name."
    )

    /// What VoiceOver reads for an item that needs attention. The first %@ is its level, such as 'Now', the second its title, the third its detail.
    static func rowSpoken(_ a: String, _ b: String, _ c: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.row.spoken",
            defaultValue: "\(a) \(b) \(c)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What VoiceOver reads for an item that needs attention. The first %@ is its level, such as 'Now', the second its title, the third its detail."
        )
    }

    /// Spoken at the end of an item that needs attention: how long it has waited. %@ is a short duration such as '5h'.
    static func rowWaiting(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.row.waiting",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken at the end of an item that needs attention: how long it has waited. %@ is a short duration such as '5h'."
        )
    }

    /// Spoken at the end of an item that needs attention: who has it, then how long it has waited. The first %@ is a name, the second a short duration such as '5h'.
    static func rowOwnerWaiting(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "ds.row.owner_waiting",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken at the end of an item that needs attention: who has it, then how long it has waited. The first %@ is a name, the second a short duration such as '5h'."
        )
    }

}
