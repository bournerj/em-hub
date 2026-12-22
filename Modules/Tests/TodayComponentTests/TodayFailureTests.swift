import Foundation
import LocalStore
import Testing

@testable import TodayComponent

/// What each side is told when the store they share stops answering.
struct TodayFailureTests {
    private let database: LocalDatabase
    private let sam: TodayComponentAssembler
    private let morgan: TodayComponentAssembler

    init() throws {
        database = try LocalDatabase()
        sam = TodayComponentAssembler(source: .local(database, identity: .sampleManager, delay: .zero))
        morgan = TodayComponentAssembler(source: .local(database, identity: .sampleHead, delay: .zero))
    }

    private func loaded() async throws -> TodaySnapshot {
        for await state in sam.observeToday() {
            if case .loaded(let snapshot) = state { return snapshot }
        }
        throw TodayRepositoryError.unavailable
    }

    private func loseTheStore() async throws {
        try await database.execute("DROP TABLE escalation_messages")
        try await database.execute("DROP TABLE escalations")
    }

    @Test func aManagerIsToldTheirEscalationOrReplyDidNotGo() async throws {
        let snapshot = try await loaded()
        let plain = try #require(snapshot.items.first { $0.level != .escalated })
        let escalated = try #require(snapshot.items.first { $0.level == .escalated })
        try await loseTheStore()
        await #expect(throws: EscalateItemError.unavailable) { try await sam.escalateItem(itemID: plain.id, note: "Help") }
        await #expect(throws: ReplyToEscalationError.unavailable) { try await sam.replyToEscalation(itemID: escalated.id, text: "Hi") }
        #expect(try await loaded().items.first { $0.id == plain.id }?.level == plain.level)
    }

    @Test func aReplyToAnEscalationThatHasGoneIsNotFound() async throws {
        let escalated = try #require(try await loaded().items.first { $0.level == .escalated })
        try await database.execute("DELETE FROM escalation_messages")
        try await database.execute("DELETE FROM escalations")
        await #expect(throws: ReplyToEscalationError.notFound) { try await sam.replyToEscalation(itemID: escalated.id, text: "Hi") }
    }

    @Test func theHeadIsToldWhenTheirAnswerDidNotGo() async throws {
        let item = try #require(try await morgan.loadTodayRollup().items.first { $0.canRespond && !$0.isAcknowledged })
        // The escalations can still be read, but nothing can be changed.
        try await database.execute("CREATE TRIGGER a BEFORE UPDATE ON escalations BEGIN SELECT RAISE(FAIL, 'read only'); END")
        try await database.execute("CREATE TRIGGER b BEFORE INSERT ON escalation_messages BEGIN SELECT RAISE(FAIL, 'read only'); END")
        await #expect(throws: HeadItemActionError.unavailable) { try await morgan.acknowledgeHeadItem(itemID: item.id) }
        await #expect(throws: HeadItemActionError.unavailable) { try await morgan.replyToHeadItem(itemID: item.id, text: "On it") }
        #expect(try await morgan.loadTodayRollup().items.first { $0.id == item.id } .map(\.isAcknowledged) == false)
    }

    @Test func refreshingShowsAnAnswerThatArrivedSince() async throws {
        let item = try #require(try await loaded().items.first { $0.level == .escalated && $0.response?.isAcknowledged == false })
        _ = try await morgan.acknowledgeHeadItem(itemID: "sam:\(item.id)")
        await sam.refreshToday()
        #expect(try await loaded().items.first { $0.id == item.id }?.response?.isAcknowledged == true)
    }

    @Test func theSampleSourceIsTheFirstManager() async {
        let sample = TodayComponentAssembler(source: .sample(delay: .zero))
        for await count in sample.observeAttentionCount() {
            #expect(count == 9)
            break
        }
    }

    @Test func losingTheStoreStillShowsTheRestOfToday() async throws {
        try await loseTheStoreBeforeLoading()
        let snapshot = try await loaded()
        #expect(!snapshot.items.isEmpty && !snapshot.items.contains { $0.level == .escalated })
    }

    private func loseTheStoreBeforeLoading() async throws {
        _ = try await morgan.loadTodayRollup()
        try await loseTheStore()
    }

    /// Someone with nobody above them can still escalate: it is kept, for no one.
    @Test func anEscalationWithNobodyToGoToReachesNobody() async throws {
        let alone = TodayComponentAssembler(source: .local(
            database, identity: TodayIdentity(accountID: "zed", name: "Zed", team: "Payments", reportsTo: nil, reportsToName: nil),
            delay: .zero
        ))
        let before = try await morgan.loadTodayRollup().items.count
        for await state in alone.observeToday() {
            guard case .loaded(let snapshot) = state else { continue }
            let item = try #require(snapshot.items.first { $0.level != .escalated })
            try await alone.escalateItem(itemID: item.id, note: "Help")
            break
        }
        #expect(try await morgan.loadTodayRollup().items.count == before)
    }

    @Test func anEscalationFromAnAreaThisVersionDoesNotKnowIsShownUnderToday() {
        let record = EscalationRecord(
            id: "a:b", itemID: "b", areaName: "somewhere new", title: "T", summary: "S", teams: [], fromID: "a", fromName: "A",
            toID: "m", toName: "", escalatedAt: .distantPast, isAcknowledged: false, thread: []
        )
        #expect(record.attentionItem(now: .now).area == .today)
    }
}
