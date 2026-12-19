// swiftformat:disable all
// swiftlint:disable all

import EMCore
import Foundation

/// How soon something needs the manager.
public enum AttentionLevel: String, Sendable, CaseIterable {
    case now, today, soon, escalated, incident, threshold
}

/// Who has an item. The UI words each case in the user's language.
public enum Owner: Hashable, Sendable {
    case person(String)
    case you
    case team
    case unassigned
}

/// What a fact is about. The UI words each case in the user's language.
public enum FactLabel: Hashable, Sendable {
    case ticket, slaLeft, owner, service, linkedWork
    case yesterday, average
    case certificate, expiresIn
    case workItem, waitingOn, blockedFor
    case repository, openPullRequests, longestWait
    case person, dueIn
    case renews, costPerYear
}

/// A value in a fact. Numbers, times and money are kept as values, not text,
/// so the UI can format them for the user's language and region.
public enum FactValue: Hashable, Sendable {
    /// A name or an identifier from the source system, shown as it is.
    case text(String)
    case duration(Duration)
    case count(Int)
    case money(Decimal, currencyCode: String)
    case date(Date)
}

public struct Fact: Hashable, Sendable {
    public let label: FactLabel
    public let value: FactValue

    public init(_ label: FactLabel, _ value: FactValue) {
        self.label = label
        self.value = value
    }
}

/// What the Head of Engineering has done about an escalated item.
public struct EscalationResponse: Hashable, Sendable {
    public let isAcknowledged: Bool
    /// The conversation, oldest first. It starts with the manager's note, if they wrote one.
    public let thread: [ThreadMessage]

    public init(isAcknowledged: Bool, thread: [ThreadMessage]) {
        self.isAcknowledged = isAcknowledged
        self.thread = thread
    }
}

/// Something that needs the manager's attention today.
///
/// `title`, `detail` and `summary` come from the source system (a ticket's
/// title, say), so the UI shows them as they are.
public struct AttentionItem: Identifiable, Hashable, Sendable {
    public let id: String
    public var level: AttentionLevel
    public let area: Area
    public let title: String
    public let detail: String
    public let summary: String
    public let owner: Owner
    /// How long it has waited. Nil when that doesn't apply.
    public let waiting: Duration?
    public let facts: [Fact]
    /// Set once the item has been escalated.
    public var response: EscalationResponse?

    public init(
        id: String,
        level: AttentionLevel,
        area: Area,
        title: String,
        detail: String,
        summary: String,
        owner: Owner,
        waiting: Duration?,
        facts: [Fact],
        response: EscalationResponse? = nil
    ) {
        self.response = response
        self.id = id
        self.level = level
        self.area = area
        self.title = title
        self.detail = detail
        self.summary = summary
        self.owner = owner
        self.waiting = waiting
        self.facts = facts
    }

    /// Items at "now" or "incident" level count as urgent.
    public var isUrgent: Bool { if __SwiftMutator.environment["AttentionItem_RelationalOperatorReplacement_104_39_3217"] != nil {level != .now || level == .incident } else if __SwiftMutator.environment["AttentionItem_ChangeLogicalConnector_104_47_3225"] != nil {level == .now && level == .incident } else if __SwiftMutator.environment["AttentionItem_RelationalOperatorReplacement_104_56_3234"] != nil {level == .now || level != .incident } else {level == .now || level == .incident }}
}
fileprivate enum __SwiftMutator {
    static let environment = ProcessInfo.processInfo.environment
}
