import Foundation

/// Every piece of user-visible text in TodayUI, as a typed key into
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
enum TodayStrings {

    /// Title of the Today screen, at the top of the window.
    static let title = LocalizedStringResource(
        "today.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Today screen, at the top of the window."
    )

    /// Hint shown inside the empty box where the manager writes a reply to the Head of Engineering.
    static let managerReplyPrompt = LocalizedStringResource(
        "today.panel.manager_reply_prompt",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint shown inside the empty box where the manager writes a reply to the Head of Engineering."
    )

    /// Name shown on the Head of Engineering's messages in a thread the manager reads.
    static let headRoleName = LocalizedStringResource(
        "today.head.role_name",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name shown on the Head of Engineering's messages in a thread the manager reads."
    )

    /// Shown in the manager's panel once the Head of Engineering has seen an escalated item.
    static let panelAcknowledgedByHead = LocalizedStringResource(
        "today.panel.acknowledged_by_head",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown in the manager's panel once the Head of Engineering has seen an escalated item."
    )

    /// Shown in the manager's panel while an escalated item has not been seen yet.
    static let panelWaitingForHead = LocalizedStringResource(
        "today.panel.waiting_for_head",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown in the manager's panel while an escalated item has not been seen yet."
    )

    /// Label of a fact in the panel: the teams an item involves.
    static let headFactTeams = LocalizedStringResource(
        "today.head.fact.teams",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a fact in the panel: the teams an item involves."
    )

    /// Label of a fact in the panel: the manager who passed an item up.
    static let headFactFrom = LocalizedStringResource(
        "today.head.fact.from",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a fact in the panel: the manager who passed an item up."
    )

    /// Label of a fact in the panel: how long an item has been waiting for the Head of Engineering.
    static let headFactWaiting = LocalizedStringResource(
        "today.head.fact.waiting",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a fact in the panel: how long an item has been waiting for the Head of Engineering."
    )

    /// Heading of the conversation between a manager and the Head of Engineering about an escalated item.
    static let headThread = LocalizedStringResource(
        "today.head.thread",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the conversation between a manager and the Head of Engineering about an escalated item."
    )

    /// Name shown on the Head of Engineering's own messages in a thread.
    static let headYou = LocalizedStringResource(
        "today.head.you",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name shown on the Head of Engineering's own messages in a thread."
    )

    /// Spoken label of a message in a thread. The first %@ is who wrote it, the second when.
    static func headMessageWhen(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.head.message_when",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken label of a message in a thread. The first %@ is who wrote it, the second when."
        )
    }

    /// Button that tells a manager the Head of Engineering has seen their escalation.
    static let headAcknowledge = LocalizedStringResource(
        "today.head.acknowledge",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tells a manager the Head of Engineering has seen their escalation."
    )

    /// Shown in the panel once an escalation has been acknowledged.
    static let headAcknowledged = LocalizedStringResource(
        "today.head.acknowledged",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown in the panel once an escalation has been acknowledged."
    )

    /// Title of the box where the Head of Engineering writes a reply to a manager.
    static let headReplyTitle = LocalizedStringResource(
        "today.head.reply_title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the box where the Head of Engineering writes a reply to a manager."
    )

    /// Hint shown inside the empty reply box.
    static let headReplyPrompt = LocalizedStringResource(
        "today.head.reply_prompt",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint shown inside the empty reply box."
    )

    /// Button that sends the reply to the manager.
    static let headSendReply = LocalizedStringResource(
        "today.head.send_reply",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that sends the reply to the manager."
    )

    /// Shown when acknowledging or replying did not work and can be tried again.
    static let headActionFailed = LocalizedStringResource(
        "today.head.action_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when acknowledging or replying did not work and can be tried again."
    )

    /// Shown when the item the Head of Engineering is responding to is no longer there.
    static let headActionGone = LocalizedStringResource(
        "today.head.action_gone",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the item the Head of Engineering is responding to is no longer there."
    )

    /// Read aloud after an escalation is acknowledged. %@ is the item's title.
    static func headAnnounceAcknowledged(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.head.announce_acknowledged",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Read aloud after an escalation is acknowledged. %@ is the item's title."
        )
    }

    /// Read aloud after a reply is sent. %@ is the item's title.
    static func headAnnounceReplied(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.head.announce_replied",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Read aloud after a reply is sent. %@ is the item's title."
        )
    }

    /// Under an item on the Head of Engineering's list. The first %@ is the teams involved such as 'Payments', the second what the source says about it.
    static func headDetail(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.head.detail",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under an item on the Head of Engineering's list. The first %@ is the teams involved such as 'Payments', the second what the source says about it."
        )
    }

    /// What a manager said when passing an item up. The first %@ is their name, the second their note.
    static func headEscalated(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.head.escalated",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What a manager said when passing an item up. The first %@ is their name, the second their note."
        )
    }

    /// An item involves every team.
    static let headAllTeams = LocalizedStringResource(
        "today.head.all_teams",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "An item involves every team."
    )

    /// Heading of the table that shows how each team is doing across every area.
    static let sectionTeams = LocalizedStringResource(
        "today.section.teams",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table that shows how each team is doing across every area."
    )

    /// Beside a heading: teams are listed alphabetically and are not compared with each other.
    static let metaNotRanked = LocalizedStringResource(
        "today.meta.not_ranked",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: teams are listed alphabetically and are not compared with each other."
    )

    /// Column heading: a team.
    static let columnTeam = LocalizedStringResource(
        "today.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team."
    )

    /// Column heading: how a team's delivery is going.
    static let columnDelivery = LocalizedStringResource(
        "today.column.delivery",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how a team's delivery is going."
    )

    /// Column heading: the share of a team's tickets within their SLA.
    static let columnServiceSla = LocalizedStringResource(
        "today.column.service_sla",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the share of a team's tickets within their SLA."
    )

    /// Column heading: how many of a team's security items are overdue.
    static let columnSecurityOverdue = LocalizedStringResource(
        "today.column.security_overdue",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many of a team's security items are overdue."
    )

    /// Column heading: how a team's forecast spend compares with its budget.
    static let columnSpendForecast = LocalizedStringResource(
        "today.column.spend_forecast",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how a team's forecast spend compares with its budget."
    )

    /// Column heading: a team's size and open roles.
    static let columnPeople = LocalizedStringResource(
        "today.column.people",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team's size and open roles."
    )

    /// A team working in sprints is on track.
    static let deliverySprintOnTrack = LocalizedStringResource(
        "today.delivery.sprint_on_track",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A team working in sprints is on track."
    )

    /// A team working in kanban has steady flow.
    static let deliveryKanbanSteady = LocalizedStringResource(
        "today.delivery.kanban_steady",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A team working in kanban has steady flow."
    )

    /// A team's work is behind plan. The first %@ is the work's name, the second how late, such as '2 weeks'.
    static func deliveryLate(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.delivery.late",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A team's work is behind plan. The first %@ is the work's name, the second how late, such as '2 weeks'."
        )
    }

    /// A team's forecast spend matches its budget.
    static let spendOnBudget = LocalizedStringResource(
        "today.spend.on_budget",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A team's forecast spend matches its budget."
    )

    /// A team's forecast spend is above its budget. %@ is a percentage such as '12%'.
    static func spendOver(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.spend.over",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A team's forecast spend is above its budget. %@ is a percentage such as '12%'."
        )
    }

    /// A team's size when it has no open roles. %lld is the number of people.
    static func peopleFull(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.people.full",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A team's size when it has no open roles. %lld is the number of people."
        )
    }

    /// A team's size and its open roles. The first %lld is the number of people, the second the number of open roles.
    static func peopleOpen(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.people.open",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A team's size and its open roles. The first %lld is the number of people, the second the number of open roles."
        )
    }

    /// Heading of the list of things that need the manager's attention.
    static let needsYou = LocalizedStringResource(
        "today.section.needs_you",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the list of things that need the manager's attention."
    )

    /// Beside the 'Needs you' heading, joining how many items there are with how many are urgent. The first %@ is the count of items, such as '7 items', the second the count that are urgent, such as '2 urgent'.
    static func listSummary(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.list.summary",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside the 'Needs you' heading, joining how many items there are with how many are urgent. The first %@ is the count of items, such as '7 items', the second the count that are urgent, such as '2 urgent'."
        )
    }

    /// How many things need the manager's attention, such as '7 items'. %lld is the number.
    static func listItems(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.list.items",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "How many things need the manager's attention, such as '7 items'. %lld is the number."
        )
    }

    /// How many of the things that need attention are urgent, such as '2 urgent'. %lld is the number.
    static func listUrgent(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.list.urgent",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "How many of the things that need attention are urgent, such as '2 urgent'. %lld is the number."
        )
    }

    /// Shown with a spinner while the list of things that need attention loads.
    static let loadingList = LocalizedStringResource(
        "today.loading.list",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the list of things that need attention loads."
    )

    /// Shown when the Today screen could not load.
    static let loadFailed = LocalizedStringResource(
        "today.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the Today screen could not load."
    )

    /// Button that tries loading the Today screen again.
    static let tryAgain = LocalizedStringResource(
        "today.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading the Today screen again."
    )

    /// The second line of an item that needs attention: the detail, then the area it belongs to. The first %@ is the detail, such as 'checkout-web', the second is the area, such as 'Engineering'.
    static func rowDetail(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.row.detail",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "The second line of an item that needs attention: the detail, then the area it belongs to. The first %@ is the detail, such as 'checkout-web', the second is the area, such as 'Engineering'."
        )
    }

    /// Small line at the top of the detail panel: the item's level, then its area. The first %@ is the level, such as 'Now', the second is the area, such as 'Service'.
    static func panelEyebrow(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.panel.eyebrow",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Small line at the top of the detail panel: the item's level, then its area. The first %@ is the level, such as 'Now', the second is the area, such as 'Service'."
        )
    }

    /// Title of the box where the manager writes a note for the Head of Engineering before escalating an item.
    static let noteTitle = LocalizedStringResource(
        "today.panel.note_title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the box where the manager writes a note for the Head of Engineering before escalating an item."
    )

    /// Hint shown inside the empty note box.
    static let notePrompt = LocalizedStringResource(
        "today.panel.note_prompt",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Hint shown inside the empty note box."
    )

    /// Button that passes an item to the Head of Engineering.
    static let escalate = LocalizedStringResource(
        "today.panel.escalate",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that passes an item to the Head of Engineering."
    )

    /// Shown in the detail panel in place of the Escalate button once an item has been escalated.
    static let escalated = LocalizedStringResource(
        "today.panel.escalated",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown in the detail panel in place of the Escalate button once an item has been escalated."
    )

    /// Shown when escalating an item did not work and the manager can try again.
    static let escalateFailed = LocalizedStringResource(
        "today.error.escalate_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when escalating an item did not work and the manager can try again."
    )

    /// Shown when the manager tries to escalate an item that has already been escalated.
    static let escalateAlready = LocalizedStringResource(
        "today.error.escalate_already",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the manager tries to escalate an item that has already been escalated."
    )

    /// Shown in the detail panel in place of the Escalate button, when the item is about one person, such as an overdue 1:1 or a review.
    static let panelPersonal = LocalizedStringResource(
        "today.panel.personal",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown in the detail panel in place of the Escalate button, when the item is about one person, such as an overdue 1:1 or a review."
    )

    /// Shown when the item is no longer on the Today screen.
    static let escalateGone = LocalizedStringResource(
        "today.error.escalate_gone",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the item is no longer on the Today screen."
    )

    /// Spoken by VoiceOver right after an item is escalated. %@ is the item's title.
    static func announceEscalated(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.announce.escalated",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken by VoiceOver right after an item is escalated. %@ is the item's title."
        )
    }

    /// Name of the 'Today' area, shown on its health figure and in the detail panel.
    static let areaToday = LocalizedStringResource(
        "today.area.today",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Today' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'My actions' area, shown on its health figure and in the detail panel.
    static let areaMyActions = LocalizedStringResource(
        "today.area.myActions",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'My actions' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'Engineering' area, shown on its health figure and in the detail panel.
    static let areaEngineering = LocalizedStringResource(
        "today.area.engineering",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Engineering' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'Delivery' area, shown on its health figure and in the detail panel.
    static let areaDelivery = LocalizedStringResource(
        "today.area.delivery",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Delivery' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'Service' area, shown on its health figure and in the detail panel.
    static let areaService = LocalizedStringResource(
        "today.area.service",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Service' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'Security' area, shown on its health figure and in the detail panel.
    static let areaSecurity = LocalizedStringResource(
        "today.area.security",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Security' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'Finance' area, shown on its health figure and in the detail panel.
    static let areaFinance = LocalizedStringResource(
        "today.area.finance",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Finance' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'People' area, shown on its health figure and in the detail panel.
    static let areaPeople = LocalizedStringResource(
        "today.area.people",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'People' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'Goals' area, shown on its health figure and in the detail panel.
    static let areaGoals = LocalizedStringResource(
        "today.area.goals",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Goals' area, shown on its health figure and in the detail panel."
    )

    /// Name of the 'Risks and decisions' area, shown on its health figure and in the detail panel.
    static let areaRisks = LocalizedStringResource(
        "today.area.risks",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the 'Risks and decisions' area, shown on its health figure and in the detail panel."
    )

    /// How soon an item needs the manager: 'Now'. A short word in a small badge.
    static let levelNow = LocalizedStringResource(
        "today.level.now",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How soon an item needs the manager: 'Now'. A short word in a small badge."
    )

    /// How soon an item needs the manager: 'Today'. A short word in a small badge.
    static let levelToday = LocalizedStringResource(
        "today.level.today",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How soon an item needs the manager: 'Today'. A short word in a small badge."
    )

    /// How soon an item needs the manager: 'Soon'. A short word in a small badge.
    static let levelSoon = LocalizedStringResource(
        "today.level.soon",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How soon an item needs the manager: 'Soon'. A short word in a small badge."
    )

    /// How soon an item needs the manager: 'Escalated'. A short word in a small badge.
    static let levelEscalated = LocalizedStringResource(
        "today.level.escalated",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How soon an item needs the manager: 'Escalated'. A short word in a small badge."
    )

    /// How soon an item needs the manager: 'Incident'. A short word in a small badge.
    static let levelIncident = LocalizedStringResource(
        "today.level.incident",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How soon an item needs the manager: 'Incident'. A short word in a small badge."
    )

    /// How soon an item needs the manager: 'Threshold'. A short word in a small badge.
    static let levelThreshold = LocalizedStringResource(
        "today.level.threshold",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How soon an item needs the manager: 'Threshold'. A short word in a small badge."
    )

    /// Shown as the owner of an item when the manager has it themselves.
    static let ownerYou = LocalizedStringResource(
        "today.owner.you",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown as the owner of an item when the manager has it themselves."
    )

    /// Shown as the owner of an item when the whole team has it.
    static let ownerTeam = LocalizedStringResource(
        "today.owner.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown as the owner of an item when the whole team has it."
    )

    /// Shown as the owner of an item when nobody has it yet.
    static let ownerUnassigned = LocalizedStringResource(
        "today.owner.unassigned",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown as the owner of an item when nobody has it yet."
    )

    /// Label of a line of detail about an item: 'Ticket'.
    static let factTicket = LocalizedStringResource(
        "today.fact.ticket",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Ticket'."
    )

    /// Label of a line of detail about an item: 'SLA left'.
    static let factSlaLeft = LocalizedStringResource(
        "today.fact.slaLeft",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'SLA left'."
    )

    /// Label of a line of detail about an item: 'Owner'.
    static let factOwner = LocalizedStringResource(
        "today.fact.owner",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Owner'."
    )

    /// Label of a line of detail about an item: 'Service'.
    static let factService = LocalizedStringResource(
        "today.fact.service",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Service'."
    )

    /// Label of a line of detail about an item: 'Linked work'.
    static let factLinkedWork = LocalizedStringResource(
        "today.fact.linkedWork",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Linked work'."
    )

    /// Label of a line of detail about an item: 'Yesterday'.
    static let factYesterday = LocalizedStringResource(
        "today.fact.yesterday",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Yesterday'."
    )

    /// Label of a line of detail about an item: 'Average'.
    static let factAverage = LocalizedStringResource(
        "today.fact.average",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Average'."
    )

    /// Label of a line of detail about an item: 'Certificate'.
    static let factCertificate = LocalizedStringResource(
        "today.fact.certificate",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Certificate'."
    )

    /// Label of a line of detail about an item: 'Expires in'.
    static let factExpiresIn = LocalizedStringResource(
        "today.fact.expiresIn",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Expires in'."
    )

    /// Label of a line of detail about an item: 'Work item'.
    static let factWorkItem = LocalizedStringResource(
        "today.fact.workItem",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Work item'."
    )

    /// Label of a line of detail about an item: 'Waiting on'.
    static let factWaitingOn = LocalizedStringResource(
        "today.fact.waitingOn",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Waiting on'."
    )

    /// Label of a line of detail about an item: 'Blocked for'.
    static let factBlockedFor = LocalizedStringResource(
        "today.fact.blockedFor",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Blocked for'."
    )

    /// Label of a line of detail about an item: 'Repository'.
    static let factRepository = LocalizedStringResource(
        "today.fact.repository",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Repository'."
    )

    /// Label of a line of detail about an item: 'Open pull requests'.
    static let factOpenPullRequests = LocalizedStringResource(
        "today.fact.openPullRequests",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Open pull requests'."
    )

    /// Label of a line of detail about an item: 'Longest wait'.
    static let factLongestWait = LocalizedStringResource(
        "today.fact.longestWait",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Longest wait'."
    )

    /// Label of a line of detail about an item: 'Person'.
    static let factPerson = LocalizedStringResource(
        "today.fact.person",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Person'."
    )

    /// Label of a line of detail about an item: 'Due in'.
    static let factDueIn = LocalizedStringResource(
        "today.fact.dueIn",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Due in'."
    )

    /// Label of a line of detail about an item: 'Renews'.
    static let factRenews = LocalizedStringResource(
        "today.fact.renews",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Renews'."
    )

    /// Label of a line of detail about an item: 'Cost per year'.
    static let factCostPerYear = LocalizedStringResource(
        "today.fact.costPerYear",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of a line of detail about an item: 'Cost per year'."
    )

    /// A length of time in days, as a headline figure. %@ is the number, such as '1.8'. Keep it very short.
    static func figureDays(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.figure.days",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in days, as a headline figure. %@ is the number, such as '1.8'. Keep it very short."
        )
    }

    /// A headline figure such as '7/8': how many out of how many. The first %lld is the part, the second the whole.
    static func figureRatio(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.figure.ratio",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A headline figure such as '7/8': how many out of how many. The first %lld is the part, the second the whole."
        )
    }

    /// Under the engineering figure: lead time is getting shorter.
    static let noteLeadTimeImproving = LocalizedStringResource(
        "today.note.lead_time_improving",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the engineering figure: lead time is getting shorter."
    )

    /// Under the delivery figure: how far through the sprint it is. The first %lld is the current day, the second the sprint's length in days.
    static func noteSprintDay(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.note.sprint_day",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the delivery figure: how far through the sprint it is. The first %lld is the current day, the second the sprint's length in days."
        )
    }

    /// Under the service figure: service-level agreements that fall due today.
    static let noteSlasDueToday = LocalizedStringResource(
        "today.note.slas_due_today",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the service figure: service-level agreements that fall due today."
    )

    /// Under the security figure: a certificate expires soon. %lld is the number of days left.
    static func noteCertificateExpires(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.note.certificate_expires",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the security figure: a certificate expires soon. %lld is the number of days left."
        )
    }

    /// Under the finance figure: yesterday's spending compared with the average. %lld is the percentage above it.
    static func noteYesterdayChange(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "today.note.yesterday_change",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the finance figure: yesterday's spending compared with the average. %lld is the percentage above it."
        )
    }

    /// Under the people figure: how many of the team are in today.
    static let notePeopleInToday = LocalizedStringResource(
        "today.note.people_in_today",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the people figure: how many of the team are in today."
    )

    /// Button in the side panel that opens the form for a new action on the viewer's own list.
    static let addAction = LocalizedStringResource(
        "today.panel.add_action",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button in the side panel that opens the form for a new action on the viewer's own list."
    )

}
