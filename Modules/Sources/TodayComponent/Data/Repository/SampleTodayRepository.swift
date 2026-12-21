import Foundation
import LocalStore
import Synchronization

/// Made-up data standing in for Jira, GitHub and the other sources, until they
/// are connected. It waits `delay` before each load and escalation, like a
/// network would, so loading and busy states can be seen.
final class SampleTodayRepository: TodayRepository {
    private struct Storage {
        var state: TodayState = .loading
        var hasStartedLoading = false
        var observers: [UUID: AsyncStream<TodayState>.Continuation] = [:]
    }

    private let storage = Mutex(Storage())
    private let delay: Duration
    private let now: @Sendable () -> Date
    private let escalations: EscalationStore
    private let identity: TodayIdentity

    init(delay: Duration, now: @escaping @Sendable () -> Date, escalations: EscalationStore, identity: TodayIdentity) {
        self.delay = delay
        self.now = now
        self.escalations = escalations
        self.identity = identity
    }

    func observeToday() -> AsyncStream<TodayState> {
        AsyncStream { continuation in
            let id = UUID()
            let (current, shouldLoad) = storage.withLock { storage -> (TodayState, Bool) in
                storage.observers[id] = continuation
                let shouldLoad = !storage.hasStartedLoading
                storage.hasStartedLoading = true
                return (storage.state, shouldLoad)
            }
            continuation.yield(current)
            continuation.onTermination = { [weak self] _ in
                self?.storage.withLock { $0.observers[id] = nil }
            }
            if shouldLoad {
                Task { await self.load() }
            }
        }
    }

    func refresh() async {
        publish(.loading)
        await load()
    }

    func item(id: AttentionItem.ID) -> AttentionItem? {
        guard case .loaded(let snapshot) = storage.withLock({ $0.state }) else { return nil }
        return snapshot.items.first { $0.id == id }
    }

    func escalate(itemID: AttentionItem.ID, note: String) async throws(TodayRepositoryError) {
        try? await Task.sleep(for: delay)
        let target = storage.withLock { storage -> AttentionItem? in
            guard case .loaded(let snapshot) = storage.state else { return nil }
            return snapshot.items.first { $0.id == itemID }
        }
        guard let target else { throw .notFound }
        let date = now()
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let recordID = EscalationRecord.id(from: identity.accountID, item: itemID)
        let thread = trimmed.isEmpty ? [] : [
            ThreadMessage(id: "\(recordID)#1", author: .manager(identity.name), text: trimmed, date: date)
        ]
        let response: EscalationResponse?
        do {
            try await escalations.add(EscalationRecord(
                id: recordID, itemID: itemID, areaName: target.area.rawValue, title: target.title,
                summary: trimmed.isEmpty ? target.summary : trimmed, teams: [identity.team], fromID: identity.accountID,
                fromName: identity.name, toID: identity.reportsTo ?? "", toName: identity.reportsToName ?? "", escalatedAt: date, isAcknowledged: false, thread: thread
            ))
            response = try await escalations.record(id: recordID)?.response
        } catch {
            throw .unavailable
        }
        let updated = storage.withLock { storage -> TodayState? in
            guard case .loaded(var snapshot) = storage.state,
                  let index = snapshot.items.firstIndex(where: { $0.id == itemID }) else { return nil }
            snapshot.items[index].level = .escalated
            snapshot.items[index].response = response
            return .loaded(snapshot)
        }
        guard let updated else { throw .notFound }
        publish(updated)
    }

    func reply(itemID: AttentionItem.ID, text: String) async throws(TodayRepositoryError) {
        try? await Task.sleep(for: delay)
        let record: EscalationRecord?
        do {
            record = try await escalations.reply(
                id: EscalationRecord.id(from: identity.accountID, item: itemID), as: .manager(identity.name), text: text, now: now()
            )
        } catch {
            throw .unavailable
        }
        guard let record else { throw .notFound }
        let updated = storage.withLock { storage -> TodayState? in
            guard case .loaded(var snapshot) = storage.state,
                  let index = snapshot.items.firstIndex(where: { $0.id == itemID }) else { return nil }
            snapshot.items[index].response = record.response
            return .loaded(snapshot)
        }
        guard let updated else { throw .notFound }
        publish(updated)
    }

    private func load() async {
        try? await Task.sleep(for: delay)
        let date = now()
        let records = (try? await escalations.sent(by: identity.accountID)) ?? []
        let own = SampleTodayData.items(for: identity.team)
        let known = Set(own.map(\.id))
        var items = own.map { item -> AttentionItem in
            guard let record = records.first(where: { $0.itemID == item.id }) else { return item }
            var escalated = item
            escalated.level = .escalated
            escalated.response = record.response
            return escalated
        }
        items += records.filter { !known.contains($0.itemID) }.map { $0.attentionItem(now: date) }
        publish(.loaded(TodaySnapshot(date: date, stats: SampleTodayData.stats(for: identity.team), items: items)))
    }

    private func publish(_ state: TodayState) {
        let observers = storage.withLock { storage -> [AsyncStream<TodayState>.Continuation] in
            storage.state = state
            return Array(storage.observers.values)
        }
        for observer in observers { observer.yield(state) }
    }
}
