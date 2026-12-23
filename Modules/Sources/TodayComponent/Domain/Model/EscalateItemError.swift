/// Why an item could not be escalated.
public enum EscalateItemError: Error, Equatable, Sendable {
    /// The item is no longer in Today.
    case notFound
    case alreadyEscalated
    /// The item is about someone's personal record, which only their manager may see.
    case personal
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
