/// What the signed-in person does, and how much of the organisation that covers.
public enum Role: Hashable, Sendable {
    case engineeringManager(team: String)
    case headOfEngineering(teamCount: Int)
}

/// Who is using the app. The role decides what they may see: personal
/// information appears only in the engineering manager's view.
public struct Viewer: Hashable, Sendable, Identifiable {
    public let id: String
    public let name: String
    public let role: Role
    /// Who they report to, if anyone. An escalation goes to this person.
    public let reportsTo: String?

    public init(id: String? = nil, name: String, role: Role, reportsTo: String? = nil) {
        self.id = id ?? name
        self.name = name
        self.role = role
        self.reportsTo = reportsTo
    }

    /// The one team whose figures they see, for an engineering manager. Nil for
    /// the Head of Engineering, who sees every team's.
    public var team: String? {
        switch role {
        case .engineeringManager(let team): team
        case .headOfEngineering: nil
        }
    }
}

public enum SessionError: Error, Equatable, Sendable {
    case unavailable
    /// There is no account with that id.
    case unknownAccount
}
