 // swiftformat:disable all
// swiftlint:disable all

import class Foundation.ProcessInfo

/// Why an item could not be escalated.
public enum EscalateItemError: Error, Equatable, Sendable {
    /// The item is no longer in Today.
    case notFound
    case alreadyEscalated
    /// Could not reach the source. Worth trying again.
    case unavailable
}

/// Why a manager's reply to an escalation was not sent.
public enum ReplyToEscalationError: Error, Equatable, Sendable {
    /// The item is no longer in Today.
    case notFound
    /// Only an escalated item has a thread.
    case notEscalated
    /// The reply had nothing in it.
    case emptyReply
    /// Could not reach the source. Worth trying again.
    case unavailable
}
