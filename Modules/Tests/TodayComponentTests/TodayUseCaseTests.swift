import EMCore
import Foundation
import LocalStore
import Synchronization
import Testing

@testable import TodayComponent

/// A repository whose answers each test sets up.
private final class FakeTodayRepository: TodayRepository {
    private struct Storage {
        var items: [AttentionItem]
        var escalations: [(id: String, note: String)] = []
        var escalationError: TodayRepositoryError?
        var replies: [(id: String, text: String)] = []
    }

    private let storage: Mutex<Storage>

    init(items: [AttentionItem] = SampleTodayData.items(for: "Payments"), escalationError: TodayRepositoryError? = nil) {
        storage = Mutex(Storage(items: items, escalationError: escalationError))
    }

    var escalations: [(id: String, note: String)] { storage.withLock { $0.escalations } }
    var replies: [(id: String, text: String)] { storage.withLock { $0.replies } }

    func observeToday() -> AsyncStream<TodayState> {
        let snapshot = TodaySnapshot(date: .distantPast, stats: [], items: storage.withLock { $0.items })
        return AsyncStream { continuation in
            continuation.yield(.loading)
            continuation.yield(.loaded(snapshot))
            continuation.finish()
        }
    }

    func refresh() async {}

    func item(id: AttentionItem.ID) -> AttentionItem? {
        storage.withLock { $0.items.first { $0.id == id } }
    }

    func escalate(itemID: AttentionItem.ID, note: String) async throws(TodayRepositoryError) {
        if let error = storage.withLock({ $0.escalationError }) { throw error }
        storage.withLock { $0.escalations.append((itemID, note)) }
    }

    func reply(itemID: AttentionItem.ID, text: String) async throws(TodayRepositoryError) {
        storage.withLock { $0.replies.append((itemID, text)) }
    }
}

struct ReplyToEscalationTests {
    private func escalatedRepository() -> FakeTodayRepository {
        var item = SampleTodayData.items(for: "Payments")[0]
        item.level = .escalated
        return FakeTodayRepository(items: [item])
    }

    @Test func passesTheTrimmedReplyOn() async throws {
        let repository = escalatedRepository()
        try await ReplyToEscalationUseCase(repository: repository)(itemID: SampleTodayData.items(for: "Payments")[0].id, text: " Thanks \n")
        #expect(repository.replies.map(\.text) == ["Thanks"])
    }

    @Test func refusesAnEmptyReply() async {
        await #expect(throws: ReplyToEscalationError.emptyReply) {
            try await ReplyToEscalationUseCase(repository: escalatedRepository())(itemID: SampleTodayData.items(for: "Payments")[0].id, text: "  ")
        }
    }

    @Test func refusesAnItemThatWasNeverEscalated() async {
        await #expect(throws: ReplyToEscalationError.notEscalated) {
            try await ReplyToEscalationUseCase(repository: FakeTodayRepository())(itemID: SampleTodayData.items(for: "Payments")[0].id, text: "Hi")
        }
    }

    @Test func refusesAnItemThatIsNotThere() async {
        await #expect(throws: ReplyToEscalationError.notFound) {
            try await ReplyToEscalationUseCase(repository: FakeTodayRepository())(itemID: "missing", text: "Hi")
        }
    }
}

struct EscalateItemTests {
    @Test func passesTheTrimmedNoteToTheRepository() async throws {
        let repository = FakeTodayRepository()
        try await EscalateItemUseCase(repository: repository)(itemID: "sup-2291", note: "  Need a second engineer \n")
        #expect(repository.escalations.map(\.id) == ["sup-2291"])
        #expect(repository.escalations.map(\.note) == ["Need a second engineer"])
    }

    @Test func rejectsAnItemThatIsNotThere() async {
        let useCase = EscalateItemUseCase(repository: FakeTodayRepository())
        await #expect(throws: EscalateItemError.notFound) {
            try await useCase(itemID: "missing", note: "")
        }
    }

    @Test func rejectsAnItemThatIsAlreadyEscalated() async {
        var item = SampleTodayData.items(for: "Payments")[0]
        item.level = .escalated
        let repository = FakeTodayRepository(items: [item])
        await #expect(throws: EscalateItemError.alreadyEscalated) {
            try await EscalateItemUseCase(repository: repository)(itemID: item.id, note: "")
        }
        #expect(repository.escalations.isEmpty)
    }

    @Test func refusesEveryPersonalItemOfEveryTeam() async throws {
        for team in ["Payments", "Identity", "Mobile", "Data"] {
            let items = SampleTodayData.items(for: team)
            let personal = items.filter(\.isPersonal)
            #expect(!personal.isEmpty)
            let repository = FakeTodayRepository(items: items)
            for item in personal {
                await #expect(throws: EscalateItemError.personal) {
                    try await EscalateItemUseCase(repository: repository)(itemID: item.id, note: "Help")
                }
            }
            #expect(repository.escalations.isEmpty)
        }
    }

    @Test func aPeopleItemIsPersonalUnlessItSaysOtherwise() async throws {
        func item(_ area: Area, _ isPersonal: Bool? = nil) -> AttentionItem {
            AttentionItem(
                id: "x", level: .soon, area: area, title: "t", detail: "d", summary: "s", owner: .you, waiting: nil, facts: [],
                isPersonal: isPersonal
            )
        }
        #expect(item(.people).isPersonal)
        #expect(!item(.service).isPersonal)
        #expect(item(.service, true).isPersonal)
        let repository = FakeTodayRepository(items: [item(.people, false)])
        try await EscalateItemUseCase(repository: repository)(itemID: "x", note: "")
        #expect(repository.escalations.map(\.id) == ["x"])
    }

    @Test func reportsWhenTheSourceCannotBeReached() async {
        let repository = FakeTodayRepository(escalationError: .unavailable)
        await #expect(throws: EscalateItemError.unavailable) {
            try await EscalateItemUseCase(repository: repository)(itemID: "sup-2291", note: "")
        }
    }
}

struct ObserveAttentionCountTests {
    @Test func countsTheItemsOnceTodayHasLoaded() async {
        let counts = ObserveAttentionCountUseCase(repository: FakeTodayRepository())()
        var seen: [Int] = []
        for await count in counts { seen.append(count) }
        #expect(seen == [7])
    }
}

struct SampleTodayRepositoryTests {
    private func repository() -> SampleTodayRepository {
        SampleTodayRepository(
            delay: .zero, now: { Date(timeIntervalSince1970: 0) },
            escalations: EscalationStore(database: (try? LocalDatabase())!), identity: .sampleManager
        )
    }

    @Test func loadsAfterTheFirstObserverArrives() async {
        var states: [TodayState] = []
        for await state in repository().observeToday() {
            states.append(state)
            if case .loaded = state { break }
        }
        #expect(states.last.map { if case .loaded(let s) = $0 { s.items.count } else { -1 } } == 9)
    }

    @Test func escalatingChangesTheItemForEveryObserver() async throws {
        let repository = repository()
        for await state in repository.observeToday() {
            if case .loaded = state { break }
        }
        try await repository.escalate(itemID: "sup-2291", note: "")
        #expect(repository.item(id: "sup-2291")?.level == .escalated)
    }

    @Test func escalatingSomethingUnknownFails() async {
        let repository = repository()
        for await state in repository.observeToday() {
            if case .loaded = state { break }
        }
        await #expect(throws: TodayRepositoryError.notFound) {
            try await repository.escalate(itemID: "missing", note: "")
        }
    }
}

struct SampleTodayStatsTests {
    private func tone(_ area: Area, _ team: String) -> Tone? { SampleTodayData.stats(for: team).first { $0.area == area }?.tone }

    @Test func tonesFollowTheFigures() {
        // An SLA due today is urgent; a certificate with under two weeks left, or spend up 10%, needs attention.
        #expect(tone(.service, "Identity") == .bad && tone(.service, "Data") == .good)
        #expect(tone(.security, "Mobile") == .warn && tone(.security, "Data") == .neutral)
        #expect(tone(.finance, "Mobile") == .warn && tone(.finance, "Data") == .neutral)
    }
}
