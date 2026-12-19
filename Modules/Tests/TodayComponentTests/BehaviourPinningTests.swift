import EMCore
import Foundation
import LocalStore
import Testing

@testable import TodayComponent

// These pin behaviour that mutation testing showed nothing was checking.

private func makeStore() throws -> EscalationStore {
    EscalationStore(database: try LocalDatabase())
}

private let epoch = Date(timeIntervalSince1970: 0)

private func attentionItem(level: AttentionLevel) -> AttentionItem {
    AttentionItem(
        id: "x", level: level, area: .service, title: "t", detail: "d", summary: "s",
        owner: .you, waiting: nil, facts: []
    )
}

private func record(toName: String, escalatedAt: Date = epoch) -> EscalationRecord {
    EscalationRecord(
        id: "sam:x", itemID: "x", areaName: "service", title: "Title", summary: "Summary", teams: ["Payments"],
        fromID: "sam", fromName: "Sam Okafor", toID: "morgan", toName: toName, escalatedAt: escalatedAt,
        isAcknowledged: false, thread: []
    )
}

struct UrgencyTests {
    @Test(arguments: AttentionLevel.allCases)
    func onlyNowAndIncidentAreUrgent(level: AttentionLevel) {
        #expect(attentionItem(level: level).isUrgent == (level == .now || level == .incident))
    }
}

struct EscalationRecordTests {
    @Test func anEscalationWithNoRecipientIsUnassigned() {
        #expect(record(toName: "").attentionItem(now: epoch).owner == .unassigned)
    }

    @Test func anEscalationOwnsItsRecipientByName() {
        #expect(record(toName: "Morgan Ellis").attentionItem(now: epoch).owner == .person("Morgan Ellis"))
    }

    @Test func waitingCountsWholeSecondsSinceEscalation() {
        let item = record(toName: "Morgan Ellis", escalatedAt: epoch).attentionItem(now: epoch.addingTimeInterval(90))
        #expect(item.waiting == .seconds(90))
    }

    @Test func waitingNeverGoesNegativeIfTheClockIsBehind() {
        let item = record(toName: "Morgan Ellis", escalatedAt: epoch.addingTimeInterval(60)).headItem(now: epoch)
        #expect(item.waiting == .zero)
    }
}

struct ReplacingItemsTests {
    private func headItem(_ id: String, acknowledged: Bool = false) -> HeadItem {
        EscalationRecord(
            id: id, itemID: id, areaName: "service", title: "Title \(id)", summary: "s", teams: ["Payments"],
            fromID: "sam", fromName: "Sam Okafor", toID: "morgan", toName: "Morgan Ellis", escalatedAt: epoch,
            isAcknowledged: acknowledged, thread: []
        ).headItem(now: epoch)
    }

    @Test func swapsOnlyTheMatchingItemAndKeepsTheOrder() {
        let rollup = TodayRollup(date: epoch, items: [headItem("a"), headItem("b"), headItem("c")], teams: [])
        let updated = rollup.replacing(headItem("b", acknowledged: true))
        #expect(updated.items.map(\.id) == ["a", "b", "c"])
        #expect(updated.items.map(\.isAcknowledged) == [false, true, false])
        #expect(updated.date == epoch)
    }

    @Test func anItemThatIsNotThereChangesNothing() {
        let rollup = TodayRollup(date: epoch, items: [headItem("a")], teams: [])
        #expect(rollup.replacing(headItem("z", acknowledged: true)) == rollup)
    }
}

/// A repository that finds the item but then fails the way the test says.
private struct FailingReplyRepository: TodayRollupRepository {
    let error: TodayRollupRepositoryError

    func rollup() async throws(TodayRollupRepositoryError) -> TodayRollup { throw error }

    func item(id: String) async -> HeadItem? {
        EscalationRecord(
            id: id, itemID: id, areaName: "service", title: "t", summary: "s", teams: [],
            fromID: "sam", fromName: "Sam", toID: "morgan", toName: "Morgan", escalatedAt: epoch,
            isAcknowledged: false, thread: []
        ).headItem(now: epoch)
    }

    func acknowledge(itemID: String) async throws(TodayRollupRepositoryError) -> HeadItem { throw error }
    func reply(itemID: String, text: String) async throws(TodayRollupRepositoryError) -> HeadItem { throw error }
}

struct ReplyErrorMappingTests {
    @Test func anItemThatVanishesWhileReplyingIsNotFound() async {
        await #expect(throws: HeadItemActionError.notFound) {
            try await ReplyToHeadItemUseCase(repository: FailingReplyRepository(error: .notFound))(itemID: "x", text: "Hi")
        }
    }

    @Test func anyOtherFailureWhileReplyingIsUnavailable() async {
        await #expect(throws: HeadItemActionError.unavailable) {
            try await ReplyToHeadItemUseCase(repository: FailingReplyRepository(error: .unavailable))(itemID: "x", text: "Hi")
        }
    }
}

struct ManagerRepositoryBehaviourTests {
    private func repository(_ store: EscalationStore, now: @escaping @Sendable () -> Date = { epoch }) -> SampleTodayRepository {
        SampleTodayRepository(delay: .zero, now: now, escalations: store, identity: .sampleManager)
    }

    private func loaded(_ repository: SampleTodayRepository) async {
        for await state in repository.observeToday() {
            if case .loaded = state { return }
        }
    }

    @Test func refreshingShowsLoadingThenTheNewData() async {
        let repository = repository((try? makeStore())!)
        var iterator = repository.observeToday().makeAsyncIterator()
        while let state = await iterator.next() {
            if case .loaded = state { break }
        }
        await repository.refresh()
        let first = await iterator.next()
        let second = await iterator.next()
        if case .loading? = first {} else { Issue.record("Expected loading, got \(String(describing: first))") }
        if case .loaded? = second {} else { Issue.record("Expected loaded, got \(String(describing: second))") }
    }

    @Test func escalatingWithoutANoteKeepsTheItemsOwnWords() async throws {
        let store = try makeStore()
        let repository = repository(store)
        await loaded(repository)
        let original = try #require(repository.item(id: "sup-2291"))
        try await repository.escalate(itemID: "sup-2291", note: "   ")
        let record = try #require(await store.record(id: "sam:sup-2291"))
        #expect(record.title == original.title && record.summary == original.summary)
        #expect(record.areaName == original.area.rawValue && record.thread.isEmpty)
    }

    @Test func escalatingSendsTheNoteAsTheSummary() async throws {
        let store = try makeStore()
        let repository = repository(store)
        await loaded(repository)
        try await repository.escalate(itemID: "sup-2291", note: " Please look ")
        let record = try #require(await store.record(id: "sam:sup-2291"))
        #expect(record.summary == "Please look" && record.thread.map(\.text) == ["Please look"])
    }

    @Test func replyingChangesOnlyThatItem() async throws {
        let store = try makeStore()
        // Threads are in date order and the seeded messages are from "now", so reply at "now" too.
        let repository = repository(store, now: { .now.addingTimeInterval(60) })
        await loaded(repository)
        let others = ["sup-2291"]
        try await repository.reply(itemID: "esc-ledger", text: "Thanks")
        #expect(repository.item(id: "esc-ledger")?.response?.thread.last?.text == "Thanks")
        for id in others { #expect(repository.item(id: id)?.response == nil) }
    }
}
