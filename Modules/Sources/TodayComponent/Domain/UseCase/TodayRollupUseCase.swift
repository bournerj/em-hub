import Foundation

/// Loads what needs the Head of Engineering today, and how each team is doing.
public protocol LoadTodayRollup: Sendable {
    func callAsFunction() async throws(TodayRollupError) -> TodayRollup
}

struct LoadTodayRollupUseCase: LoadTodayRollup {
    let repository: any TodayRollupRepository

    func callAsFunction() async throws(TodayRollupError) -> TodayRollup {
        do { return try await repository.rollup() } catch { throw .unavailable }
    }
}

/// How many items are on the Head of Engineering's Today, acknowledged ones
/// included, because they stay on the screen. That number doesn't change while
/// they are signed in, so it is emitted once; nothing is emitted if loading fails.
struct ObserveHeadAttentionCountUseCase: ObserveAttentionCount {
    let repository: any TodayRollupRepository

    func callAsFunction() -> AsyncStream<Int> {
        AsyncStream { continuation in
            let task = Task {
                if let rollup = try? await repository.rollup() { continuation.yield(rollup.items.count) }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

/// Lets the manager know the Head of Engineering has seen an escalation.
public protocol AcknowledgeHeadItem: Sendable {
    func callAsFunction(itemID: String) async throws(HeadItemActionError) -> HeadItem
}

/// Answers an escalation. The reply joins the thread and counts as acknowledging it.
public protocol ReplyToHeadItem: Sendable {
    func callAsFunction(itemID: String, text: String) async throws(HeadItemActionError) -> HeadItem
}

struct AcknowledgeHeadItemUseCase: AcknowledgeHeadItem {
    let repository: any TodayRollupRepository

    func callAsFunction(itemID: String) async throws(HeadItemActionError) -> HeadItem {
        do {
            guard let item = await repository.item(id: itemID) else { throw HeadItemActionError.notFound }
            guard item.canRespond else { throw HeadItemActionError.notAnEscalation }
            if item.isAcknowledged { return item }
            return try await repository.acknowledge(itemID: itemID)
        } catch let error as HeadItemActionError {
            throw error
        } catch let error as TodayRollupRepositoryError {
            throw error == .notFound ? .notFound : .unavailable
        } catch {
            throw .unavailable
        }
    }
}

struct ReplyToHeadItemUseCase: ReplyToHeadItem {
    let repository: any TodayRollupRepository

    func callAsFunction(itemID: String, text: String) async throws(HeadItemActionError) -> HeadItem {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw .emptyReply }
        do {
            guard let item = await repository.item(id: itemID) else { throw HeadItemActionError.notFound }
            guard item.canRespond else { throw HeadItemActionError.notAnEscalation }
            return try await repository.reply(itemID: itemID, text: trimmed)
        } catch let error as HeadItemActionError {
            throw error
        } catch let error as TodayRollupRepositoryError {
            throw error == .notFound ? .notFound : .unavailable
        } catch {
            throw .unavailable
        }
    }
}
