import EMCore
import Foundation

/// The area of the app an action came from.
public enum ActionArea: String, CaseIterable, Hashable, Sendable {
    // In the order of the sidebar.
    case engineering, delivery, service, security, finance, people, goals, risks
}

/// Where an action came from.
public enum ActionSource: Hashable, Sendable {
    case area(ActionArea)
    /// Handed up by an engineering manager.
    case escalation
}

/// How soon an action is due, for grouping.
public enum ActionGroup: Int, CaseIterable, Hashable, Sendable {
    case today, thisWeek, later
}

public struct OpenAction: Identifiable, Hashable, Sendable {
    public let id: String
    /// What to do, in the words of whoever wrote it.
    public let title: String
    public let source: ActionSource
    public let due: Date
    /// Time until the due date, in whole days. Negative once it has passed.
    public let dueIn: Duration

    public init(id: String, title: String, source: ActionSource, due: Date, dueIn: Duration) {
        self.id = id
        self.title = title
        self.source = source
        self.due = due
        self.dueIn = dueIn
    }

    public var isOverdue: Bool { dueIn < .zero }
    public var isDueToday: Bool { dueIn == .zero }

    /// Overdue is urgent; due today needs attention.
    public var tone: Tone {
        if isOverdue { .bad } else if isDueToday { .warn } else { .neutral }
    }

    /// Overdue and today's actions come first, then the next seven days.
    public var group: ActionGroup {
        if dueIn <= .zero { .today } else if dueIn <= .seconds(7 * 86400) { .thisWeek } else { .later }
    }
}

/// An action somebody is adding. It always says what to do.
public struct NewAction: Hashable, Sendable {
    public let title: String
    public let source: ActionSource
    /// The day it is due. The time of day doesn't matter.
    public let due: Date

    /// Nil if the title has nothing in it but spaces.
    public init?(title: String, source: ActionSource, due: Date) {
        guard let title = Self.cleaned(title) else { return nil }
        self.title = title
        self.source = source
        self.due = due
    }

    /// The title without spaces around it, or nil if that leaves nothing.
    public static func cleaned(_ title: String) -> String? {
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? nil : cleaned
    }
}

/// An action that has been marked done, kept so it can be looked back on for
/// 1:1 prep and reviews.
public struct DoneAction: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let source: ActionSource
    /// When it was marked done.
    public let completed: Date

    public init(id: String, title: String, source: ActionSource, completed: Date) {
        self.id = id
        self.title = title
        self.source = source
        self.completed = completed
    }
}

public struct ActionSection: Identifiable, Hashable, Sendable {
    public let group: ActionGroup
    public let actions: [OpenAction]
    public var id: ActionGroup { group }

    public init(group: ActionGroup, actions: [OpenAction]) {
        self.group = group
        self.actions = actions
    }
}

/// Who is looking. The engineering manager's list is grouped by when things
/// are due; the Head of Engineering's is one list with where each came from.
public enum ActionsAudience: Hashable, Sendable {
    case engineeringManager(team: String)
    case headOfEngineering
}

public struct ActionsOverview: Hashable, Sendable {
    public let audience: ActionsAudience
    /// Soonest first.
    public let actions: [OpenAction]
    /// The most recently completed actions, newest first.
    public let done: [DoneAction]

    public init(audience: ActionsAudience, actions: [OpenAction], done: [DoneAction] = []) {
        self.audience = audience
        self.actions = actions
        self.done = done
    }

    /// The actions grouped by when they are due, leaving out empty groups.
    public var sections: [ActionSection] {
        ActionGroup.allCases.compactMap { group in
            let matching = actions.filter { $0.group == group }
            return matching.isEmpty ? nil : ActionSection(group: group, actions: matching)
        }
    }
}

public enum ActionsError: Error, Equatable, Sendable {
    case unavailable
    case notFound
}
