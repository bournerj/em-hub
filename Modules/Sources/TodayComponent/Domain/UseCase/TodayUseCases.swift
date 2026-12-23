import Foundation

/// What needs the manager today: loading, the figures and items, or failed.
/// Emits the current state straight away, then every change.
public protocol ObserveToday: Sendable {
    func callAsFunction() -> AsyncStream<TodayState>
}

/// Fetches Today again.
public protocol RefreshToday: Sendable {
    func callAsFunction() async
}

/// How many items are on the viewer's Today. Emits only once Today has loaded.
public protocol ObserveAttentionCount: Sendable {
    func callAsFunction() -> AsyncStream<Int>
}

/// Passes an item to the Head of Engineering, with a note.
public protocol EscalateItem: Sendable {
    func callAsFunction(itemID: String, note: String) async throws(EscalateItemError)
}

/// Answers the Head of Engineering in an escalated item's thread.
public protocol ReplyToEscalation: Sendable {
    func callAsFunction(itemID: String, text: String) async throws(ReplyToEscalationError)
}

struct ObserveTodayUseCase: ObserveToday {
    let repository: any TodayRepository

    func callAsFunction() -> AsyncStream<TodayState> {
        repository.observeToday()
    }
}

struct RefreshTodayUseCase: RefreshToday {
    let repository: any TodayRepository

    func callAsFunction() async {
        await repository.refresh()
    }
}

struct ObserveAttentionCountUseCase: ObserveAttentionCount {
    let repository: any TodayRepository

    func callAsFunction() -> AsyncStream<Int> {
        let states = repository.observeToday()
        return AsyncStream { continuation in
            let task = Task {
                for await state in states {
                    if case .loaded(let snapshot) = state {
                        continuation.yield(snapshot.items.count)
                    }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

struct EscalateItemUseCase: EscalateItem {
    let repository: any TodayRepository

    func callAsFunction(itemID: String, note: String) async throws(EscalateItemError) {
        guard let item = repository.item(id: itemID) else { throw .notFound }
        guard item.level != .escalated else { throw .alreadyEscalated }
        guard !item.isPersonal else { throw .personal }
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            try await repository.escalate(itemID: itemID, note: trimmedNote)
        } catch {
            switch error {
            case .notFound: throw .notFound
            case .unavailable: throw .unavailable
            }
        }
    }
}

struct ReplyToEscalationUseCase: ReplyToEscalation {
    let repository: any TodayRepository

    func callAsFunction(itemID: String, text: String) async throws(ReplyToEscalationError) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw .emptyReply }
        guard let item = repository.item(id: itemID) else { throw .notFound }
        guard item.level == .escalated else { throw .notEscalated }
        do {
            try await repository.reply(itemID: itemID, text: trimmed)
        } catch {
            switch error {
            case .notFound: throw .notFound
            case .unavailable: throw .unavailable
            }
        }
    }
}
