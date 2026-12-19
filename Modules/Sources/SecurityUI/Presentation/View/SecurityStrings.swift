import Foundation

/// Every piece of user-visible text in SecurityUI, as a typed key into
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
enum SecurityStrings {

    /// Title of the Security screen, at the top of the window.
    static let title = LocalizedStringResource(
        "security.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Security screen, at the top of the window."
    )

    /// Short description beside the Security title.
    static let subtitle = LocalizedStringResource(
        "security.subtitle",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the Security title."
    )

    /// Shown with a spinner while the Security screen loads.
    static let loadingScreen = LocalizedStringResource(
        "security.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the Security screen loads."
    )

    /// Shown when the Security screen could not load.
    static let loadFailed = LocalizedStringResource(
        "security.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the Security screen could not load."
    )

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "security.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Name of a security figure: how many critical vulnerabilities are open. Shown above its number.
    static let metricCriticalVulnerabilities = LocalizedStringResource(
        "security.metric.critical_vulnerabilities",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a security figure: how many critical vulnerabilities are open. Shown above its number."
    )

    /// Name of a security figure: how many high-severity vulnerabilities are open. Shown above its number.
    static let metricHighVulnerabilities = LocalizedStringResource(
        "security.metric.high_vulnerabilities",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a security figure: how many high-severity vulnerabilities are open. Shown above its number."
    )

    /// Name of a security figure: how many certificates, domains or secrets expire within 30 days. Shown above its number.
    static let metricExpiringIn30Days = LocalizedStringResource(
        "security.metric.expiring_in_30_days",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a security figure: how many certificates, domains or secrets expire within 30 days. Shown above its number."
    )

    /// Name of a security figure: how many checks of who has access to what are due. Shown above its number.
    static let metricAccessReviewsDue = LocalizedStringResource(
        "security.metric.access_reviews_due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a security figure: how many checks of who has access to what are due. Shown above its number."
    )

    /// Name of a security figure: the date of the next external audit. Shown above the date.
    static let metricNextAudit = LocalizedStringResource(
        "security.metric.next_audit",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a security figure: the date of the next external audit. Shown above the date."
    )

    /// Under a figure of zero: nothing is open.
    static let noteNoneOpen = LocalizedStringResource(
        "security.note.none_open",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a figure of zero: nothing is open."
    )

    /// Under a figure: how many of these vulnerabilities are late. %lld is the number.
    static func notePastFixDate(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "security.note.past_fix_date",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure: how many of these vulnerabilities are late. %lld is the number."
        )
    }

    /// Under the expiring figure: how long until the first item expires. %@ is a duration such as '3 days'.
    static func noteNextIn(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "security.note.next_in",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the expiring figure: how long until the first item expires. %@ is a duration such as '3 days'."
        )
    }

    /// Under the access reviews figure: the date they are due. %@ is a date such as '31 December'.
    static func noteDueBy(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "security.note.due_by",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the access reviews figure: the date they are due. %@ is a date such as '31 December'."
        )
    }

    /// Heading of the table of open vulnerabilities.
    static let sectionVulnerabilities = LocalizedStringResource(
        "security.section.vulnerabilities",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of open vulnerabilities."
    )

    /// Beside a heading: the oldest findings come first.
    static let metaOldestFirst = LocalizedStringResource(
        "security.meta.oldest_first",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the oldest findings come first."
    )

    /// Column heading: a security finding.
    static let columnFinding = LocalizedStringResource(
        "security.column.finding",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a security finding."
    )

    /// Column heading: the code repository a finding is in.
    static let columnRepository = LocalizedStringResource(
        "security.column.repository",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the code repository a finding is in."
    )

    /// Column heading: how serious a vulnerability is.
    static let columnSeverity = LocalizedStringResource(
        "security.column.severity",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how serious a vulnerability is."
    )

    /// Column heading: how long ago a vulnerability was found.
    static let columnAge = LocalizedStringResource(
        "security.column.age",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how long ago a vulnerability was found."
    )

    /// Column heading: when a vulnerability must be fixed by.
    static let columnFixDue = LocalizedStringResource(
        "security.column.fix_due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: when a vulnerability must be fixed by."
    )

    /// How serious a vulnerability is: the worst level.
    static let severityCritical = LocalizedStringResource(
        "security.severity.critical",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How serious a vulnerability is: the worst level."
    )

    /// How serious a vulnerability is: the second worst level.
    static let severityHigh = LocalizedStringResource(
        "security.severity.high",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How serious a vulnerability is: the second worst level."
    )

    /// How serious a vulnerability is: the middle level.
    static let severityMedium = LocalizedStringResource(
        "security.severity.medium",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How serious a vulnerability is: the middle level."
    )

    /// How serious a vulnerability is: the mildest level.
    static let severityLow = LocalizedStringResource(
        "security.severity.low",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How serious a vulnerability is: the mildest level."
    )

    /// A vulnerability has missed its fix date. %@ is how long ago, such as '4 days'.
    static func fixLate(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "security.fix.late",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A vulnerability has missed its fix date. %@ is how long ago, such as '4 days'."
        )
    }

    /// A vulnerability's fix date is coming. %@ is how long until it, such as '2 days'.
    static func fixIn(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "security.fix.in",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A vulnerability's fix date is coming. %@ is how long until it, such as '2 days'."
        )
    }

    /// Heading of the table of certificates, domains and secrets that will expire.
    static let sectionExpiring = LocalizedStringResource(
        "security.section.expiring",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of certificates, domains and secrets that will expire."
    )

    /// Beside a heading: the kinds of things listed.
    static let metaExpiring = LocalizedStringResource(
        "security.meta.expiring",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the kinds of things listed."
    )

    /// Column heading: a certificate, domain or secret.
    static let columnItem = LocalizedStringResource(
        "security.column.item",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a certificate, domain or secret."
    )

    /// Column heading: who looks after something.
    static let columnOwner = LocalizedStringResource(
        "security.column.owner",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: who looks after something."
    )

    /// Column heading: how long until something expires.
    static let columnExpires = LocalizedStringResource(
        "security.column.expires",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how long until something expires."
    )

    /// Heading of the table of access reviews and audits.
    static let sectionTasks = LocalizedStringResource(
        "security.section.tasks",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of access reviews and audits."
    )

    /// Beside a heading: the list covers the next three months.
    static let metaNext3Months = LocalizedStringResource(
        "security.meta.next_3_months",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the list covers the next three months."
    )

    /// Column heading: a review or audit task.
    static let columnTask = LocalizedStringResource(
        "security.column.task",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a review or audit task."
    )

    /// Column heading: the date something is due.
    static let columnDue = LocalizedStringResource(
        "security.column.due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the date something is due."
    )

    /// Small line at the top of the vulnerability panel. The first %@ is the severity such as 'High', the second how late or soon the fix is, such as '4 days late'.
    static func panelEyebrow(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "security.panel.eyebrow",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Small line at the top of the vulnerability panel. The first %@ is the severity such as 'High', the second how late or soon the fix is, such as '4 days late'."
        )
    }

    /// Label of a line of detail: the repository the vulnerability is in.
    static let factRepository = LocalizedStringResource(
        "security.fact.repository",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the repository the vulnerability is in."
    )

    /// Label of a line of detail: the day the vulnerability was found.
    static let factFound = LocalizedStringResource(
        "security.fact.found",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the day the vulnerability was found."
    )

    /// Label of a line of detail: the day the vulnerability must be fixed by.
    static let factFixDue = LocalizedStringResource(
        "security.fact.fix_due",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: the day the vulnerability must be fixed by."
    )

    /// Label of a line of detail: what will fix the vulnerability.
    static let factFixedIn = LocalizedStringResource(
        "security.fact.fixed_in",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: what will fix the vulnerability."
    )

    /// Label of a line of detail: who is fixing the vulnerability.
    static let factOwner = LocalizedStringResource(
        "security.fact.owner",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail: who is fixing the vulnerability."
    )

    /// What will fix a vulnerability: the next small update of a package.
    static let fixNextPatch = LocalizedStringResource(
        "security.fix.next_patch",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "What will fix a vulnerability: the next small update of a package."
    )

    /// What will fix a vulnerability: the next feature update of a package.
    static let fixNextMinor = LocalizedStringResource(
        "security.fix.next_minor",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "What will fix a vulnerability: the next feature update of a package."
    )

    /// What will fix a vulnerability: changing a setting, not code.
    static let fixConfiguration = LocalizedStringResource(
        "security.fix.configuration",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "What will fix a vulnerability: changing a setting, not code."
    )

    /// What will fix a vulnerability: nothing is available yet.
    static let fixNone = LocalizedStringResource(
        "security.fix.none",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "What will fix a vulnerability: nothing is available yet."
    )

    /// Short description beside the Security title for the Head of Engineering.
    static let subtitleRollup = LocalizedStringResource(
        "security.subtitle.rollup",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the Security title for the Head of Engineering."
    )

    /// Name of a security figure: how many vulnerabilities across teams are past their fix date. Shown above its number.
    static let metricPastFixDate = LocalizedStringResource(
        "security.metric.past_fix_date",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a security figure: how many vulnerabilities across teams are past their fix date. Shown above its number."
    )

    /// Under a figure: it has fallen from an earlier number. %lld is that number.
    static func noteDownFrom(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "security.note.down_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure: it has fallen from an earlier number. %lld is that number."
        )
    }

    /// Heading of the table of vulnerabilities by team.
    static let sectionExposure = LocalizedStringResource(
        "security.section.exposure",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of vulnerabilities by team."
    )

    /// Beside a heading: the counts are of what is open right now.
    static let metaOpenToday = LocalizedStringResource(
        "security.meta.open_today",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the counts are of what is open right now."
    )

    /// Column heading: a team.
    static let columnTeam = LocalizedStringResource(
        "security.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team."
    )

    /// Column heading: how many high-severity vulnerabilities a team has open.
    static let columnHigh = LocalizedStringResource(
        "security.column.high",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many high-severity vulnerabilities a team has open."
    )

    /// Column heading: how many medium-severity vulnerabilities a team has open.
    static let columnMedium = LocalizedStringResource(
        "security.column.medium",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many medium-severity vulnerabilities a team has open."
    )

    /// Column heading: how many of a team's vulnerabilities are past their fix date.
    static let columnPastFixDate = LocalizedStringResource(
        "security.column.past_fix_date",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many of a team's vulnerabilities are past their fix date."
    )

    /// Column heading: how many of a team's certificates, domains or secrets expire within 30 days.
    static let columnExpiring = LocalizedStringResource(
        "security.column.expiring_30_days",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many of a team's certificates, domains or secrets expire within 30 days."
    )

    /// Heading of the table of audits and reviews across teams.
    static let sectionAudits = LocalizedStringResource(
        "security.section.audits",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of audits and reviews across teams."
    )

    /// Column heading: the teams an audit covers.
    static let columnTeams = LocalizedStringResource(
        "security.column.teams",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the teams an audit covers."
    )

    /// An audit covers every team.
    static let teamsAll = LocalizedStringResource(
        "security.teams.all",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "An audit covers every team."
    )

}
