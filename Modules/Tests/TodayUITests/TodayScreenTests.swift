import EMCore
import LocalStore
import ScreenTesting
import SwiftUI
import Testing
import TodayComponent

@testable import TodayUI

/// Fails once, then hands over to the real thing.
private struct FlakyRollup: LoadTodayRollup {
    let real: any LoadTodayRollup
    let first = FailOnce()

    func callAsFunction() async throws(TodayRollupError) -> TodayRollup {
        if first.shouldFail() { throw .unavailable }
        return try await real()
    }
}

/// Reports a failure, and the loaded state once it is asked to refresh.
private final class FlakyToday: ObserveToday, RefreshToday, @unchecked Sendable {
    private let stream: AsyncStream<TodayState>
    private let continuation: AsyncStream<TodayState>.Continuation
    private let loaded: TodayState

    init(then loaded: TodayState) {
        (stream, continuation) = AsyncStream.makeStream()
        self.loaded = loaded
        continuation.yield(.failed)
    }

    func callAsFunction() -> AsyncStream<TodayState> { stream }
    func callAsFunction() async { continuation.yield(loaded) }
}

private struct Refuses: EscalateItem, ReplyToEscalation, AcknowledgeHeadItem, ReplyToHeadItem {
    func callAsFunction(itemID: String, note: String) async throws(EscalateItemError) { throw .unavailable }
    func callAsFunction(itemID: String, text: String) async throws(ReplyToEscalationError) { throw .unavailable }
    func callAsFunction(itemID: String) async throws(HeadItemActionError) -> HeadItem { throw .unavailable }
    func callAsFunction(itemID: String, text: String) async throws(HeadItemActionError) -> HeadItem { throw .unavailable }
}

/// The screens as they are drawn, with the component's own made-up data. The
/// manager and the Head of Engineering share a database, as they do in the app.
@MainActor
struct TodayScreenTests {
    private let database: LocalDatabase
    private let sam: TodayComponentAssembler
    private let morgan: TodayComponentAssembler

    init() throws {
        database = try LocalDatabase()
        sam = Self.signInAsSam(database)
        morgan = TodayComponentAssembler(source: .local(
            database,
            identity: TodayIdentity(accountID: "morgan", name: "Morgan Ellis", team: "", reportsTo: nil, reportsToName: nil),
            delay: .zero
        ))
    }

    private static func signInAsSam(_ database: LocalDatabase) -> TodayComponentAssembler {
        TodayComponentAssembler(source: .local(
            database,
            identity: TodayIdentity(
                accountID: "sam", name: "Sam Okafor", team: "Payments", reportsTo: "morgan", reportsToName: "Morgan Ellis"
            ),
            delay: .zero
        ))
    }

    private func managerScreen(_ component: TodayComponentAssembler? = nil) -> HostedScreen {
        HostedScreen(NavigationStack { TodayUIAssembler(todayComponentAssembler: component ?? sam).makeTodayScreen { _ in } })
    }

    private func headScreen() -> HostedScreen {
        HostedScreen(NavigationStack { TodayUIAssembler(todayComponentAssembler: morgan).makeTodayRollupScreen {} })
    }

    private func snapshot() async throws -> TodaySnapshot {
        for await state in sam.observeToday() {
            if case .loaded(let snapshot) = state { return snapshot }
        }
        throw HostedScreen.NotFound(description: "Today never loaded")
    }

    // MARK: Manager

    @Test func aManagerSeesEveryItemAndHowManyAreUrgent() async throws {
        let snapshot = try await snapshot()
        let screen = managerScreen()
        try await screen.waitFor(try #require(snapshot.items.first).title)
        for item in snapshot.items {
            #expect(screen.spoken.contains(item.title))
            #expect(screen.spoken.contains(item.detailLine))
        }
        for stat in snapshot.stats { #expect(screen.spoken.contains(stat.figure.text)) }
        #expect(screen.spoken.contains("\(snapshot.urgentCount) urgent"))
        #expect(!screen.subtitle.isEmpty)
    }

    @Test func everyItemOpensItsFactsAndCloseShutsThem() async throws {
        let items = try await snapshot().items
        let screen = managerScreen()
        for item in items {
            try await screen.press(item.title)
            try await screen.waitFor(item.summary)
            for fact in item.facts { #expect(screen.spoken.contains(fact.value.text)) }
        }
        try await screen.press("Close panel")
        try await screen.waitUntilGone("Close panel")
    }

    @Test func draggingThePanelShutClearsTheSelection() async throws {
        let item = try #require(try await snapshot().items.first)
        let screen = managerScreen()
        try await screen.press(item.title)
        try await screen.waitFor(item.summary)
        #expect(try screen.control(item.title).isSelected)
        try await screen.dragPanelShut()
        try await screen.waitUntilGone(item.summary)
        try await screen.waitUntil("nothing is selected") { try !screen.control(item.title).isSelected }
    }

    @Test func anEscalationGoesToTheHeadAndTheReplyComesBack() async throws {
        let item = try #require(try await snapshot().items.first { $0.level != .escalated })
        let manager = managerScreen()
        try await manager.press(item.title)
        try await manager.waitFor(item.summary)
        try await manager.type("I need a second engineer")
        try await manager.press(String(localized: TodayStrings.escalate))
        try await manager.waitFor(String(localized: TodayStrings.panelWaitingForHead), "I need a second engineer")

        let head = headScreen()
        try await head.press(item.title)
        try await head.waitFor(String(localized: TodayStrings.headThread))
        try await head.press(String(localized: TodayStrings.headAcknowledge))
        try await head.waitFor(String(localized: TodayStrings.headAcknowledged))
        try await head.type("Yes, from January")
        try await head.press(String(localized: TodayStrings.headSendReply))
        try await head.waitFor("Yes, from January")

        // Signing in again loads Today afresh, as it does in the app.
        let after = managerScreen(Self.signInAsSam(database))
        try await after.press(item.title)
        try await after.waitFor(String(localized: TodayStrings.panelAcknowledgedByHead), "Yes, from January")
        try await after.type("Thank you")
        try await after.press(String(localized: TodayStrings.headSendReply))
        try await after.waitFor("Thank you")
        let thread = try #require(try await morgan.loadTodayRollup().items.first { $0.title == item.title }).thread
        #expect(thread.map(\.text) == ["I need a second engineer", "Yes, from January", "Thank you"])
    }

    @Test func aManagersFailedEscalationAndReplySaySo() async throws {
        let first = try await snapshot().items
        let plain = try #require(first.first { $0.level != .escalated })
        let other = try #require(first.last { $0.level != .escalated && $0.id != plain.id })
        try await sam.escalateItem(itemID: other.id, note: "Help")
        let today = TodayState.loaded(try await snapshot())
        let source = FlakyToday(then: today)
        let screen = HostedScreen(NavigationStack {
            TodayScreen(viewModel: RealTodayViewModel(
                observeToday: source, refreshToday: source, escalateItem: Refuses(), replyToEscalation: Refuses()
            )) { _ in }
        })
        try await screen.press("Try again")
        try await screen.press(plain.title)
        try await screen.waitFor(plain.summary)
        try await screen.press(String(localized: TodayStrings.escalate))
        try await screen.waitFor(EscalationFailure.unavailable.text)

        try await screen.press(other.title)
        try await screen.waitFor(String(localized: TodayStrings.panelWaitingForHead))
        try await screen.press(String(localized: TodayStrings.headSendReply))
        try await screen.waitFor(HeadItemActionFailure.unavailable.text)
    }

    @Test func anActionCanBeAddedInTheItemsOwnAreaEscalatedOrNot() async throws {
        let items = try await snapshot().items
        let plain = try #require(items.first { $0.level != .escalated })
        let escalated = try #require(items.last { $0.level != .escalated && $0.area != plain.area })
        try await sam.escalateItem(itemID: escalated.id, note: "Help")
        var asked: [Area] = []
        let screen = HostedScreen(NavigationStack {
            TodayUIAssembler(todayComponentAssembler: sam).makeTodayScreen { asked.append($0) }
        })
        try await screen.press(plain.title)
        try await screen.waitFor(plain.summary)
        try await screen.press("Add action")
        try await screen.press(escalated.title)
        try await screen.waitFor(String(localized: TodayStrings.panelWaitingForHead))
        try await screen.press("Add action")
        #expect(asked == [plain.area, escalated.area])
    }

    @Test func aPersonalItemCannotBeEscalatedButCanBecomeAnAction() async throws {
        let items = try await snapshot().items
        let item = try #require(items.first { $0.isPersonal })
        let plain = try #require(items.first { !$0.isPersonal && $0.level != .escalated })
        var asked: [Area] = []
        let screen = HostedScreen(NavigationStack {
            TodayUIAssembler(todayComponentAssembler: sam).makeTodayScreen { asked.append($0) }
        })
        let escalate = String(localized: TodayStrings.escalate)
        // The list says "Escalated" too, so look for the button itself.
        func canEscalate() -> Bool { screen.elements.contains { $0.role == "AXButton" && $0.label == escalate } }
        try await screen.press(plain.title)
        try await screen.waitFor(plain.summary)
        #expect(canEscalate())
        try await screen.press(item.title)
        try await screen.waitFor(item.summary, String(localized: TodayStrings.panelPersonal))
        #expect(!canEscalate())
        #expect(!screen.spoken.contains(String(localized: TodayStrings.noteTitle)))
        try await screen.press("Add action")
        #expect(asked == [item.area])
    }

    // MARK: Head of Engineering

    @Test func theHeadCanAddAnActionFromAnEscalation() async throws {
        let item = try #require(try await morgan.loadTodayRollup().items.first { $0.canRespond })
        var asked = 0
        let screen = HostedScreen(NavigationStack {
            TodayUIAssembler(todayComponentAssembler: morgan).makeTodayRollupScreen { asked += 1 }
        })
        try await screen.press(item.title)
        try await screen.press("Add action")
        #expect(asked == 1)
    }

    @Test func theHeadsTableSaysWhichTeamsNeedAttention() async throws {
        let teams = try await morgan.loadTodayRollup().teams
        #expect(Set(teams.map(\.slaTone)).count > 1)
        let screen = headScreen()
        try await screen.waitFor(try #require(teams.first).team)
        for team in teams {
            #expect(try screen.row(team.team, columns: 6).dropLast() == [
                HostedScreen.status(team.delivery.text, team.delivery.tone),
                HostedScreen.status(team.serviceSla.formatted(.percent.precision(.fractionLength(0))), team.slaTone),
                HostedScreen.status(team.securityOverdue.formatted(), team.securityTone),
                HostedScreen.status(team.spend.text, team.spend.tone),
            ])
        }
    }

    @Test func theHeadSeesItemsAndEveryTeam() async throws {
        let rollup = try await morgan.loadTodayRollup()
        let screen = headScreen()
        try await screen.waitFor(try #require(rollup.items.first).title)
        for item in rollup.items { #expect(screen.spoken.contains(item.title)) }
        for team in rollup.teams {
            #expect(screen.spoken.contains(team.delivery.text))
            #expect(screen.spoken.contains(team.peopleText))
        }
        #expect(!screen.subtitle.isEmpty)
    }

    @Test func theHeadsPanelClosesFromTheButtonAndByDragging() async throws {
        let screen = headScreen()
        let item = try #require(try await morgan.loadTodayRollup().items.first)
        try await screen.press(item.title)
        try await screen.waitFor("Close panel")
        try await screen.press("Close panel")
        try await screen.waitUntilGone("Close panel")
        try await screen.press(item.title)
        try await screen.waitFor("Close panel")
        #expect(try screen.control(item.title).isSelected)
        try await screen.dragPanelShut()
        try await screen.waitUntil("nothing is selected") { try !screen.control(item.title).isSelected }
        try await screen.waitUntilGone("Close panel")
    }

    @Test func aHeadsFailedLoadAndActionSaySo() async throws {
        let item = try #require(try await morgan.loadTodayRollup().items.first { $0.canRespond && !$0.isAcknowledged })
        let screen = HostedScreen(NavigationStack {
            TodayRollupScreen(viewModel: RealTodayRollupViewModel(
                loadTodayRollup: FlakyRollup(real: morgan.loadTodayRollup), acknowledgeHeadItem: Refuses(), replyToHeadItem: Refuses()
            )) {}
        })
        try await screen.press("Try again")
        try await screen.press(item.title)
        try await screen.press(String(localized: TodayStrings.headAcknowledge))
        try await screen.waitFor(HeadItemActionFailure.unavailable.text)
    }
}

/// Words that no made-up item uses today, but a real one could.
@MainActor
struct TodayWordingTests {
    @Test func everyLevelHasItsOwnNameAndATone() {
        #expect(Set(AttentionLevel.allCases.map { String(localized: $0.title) }).count == AttentionLevel.allCases.count)
        #expect(AttentionLevel.allCases.filter { $0.tone == .bad } == [.now, .incident])
        #expect(AttentionLevel.allCases.filter { $0.badgeTone == .red } == [.now])
    }

    @Test func everyFactLabelIsWorded() {
        let labels: [FactLabel] = [
            .ticket, .slaLeft, .owner, .service, .linkedWork, .yesterday, .average, .certificate, .expiresIn, .workItem,
            .waitingOn, .blockedFor, .repository, .openPullRequests, .longestWait, .person, .dueIn, .renews, .costPerYear,
        ]
        for label in labels { #expect(!String(localized: label.title).contains("today.fact")) }
        #expect(FactValue.count(1200).text == 1200.formatted())
    }

    @Test func eachFailureTellsThePersonWhatWentWrong() {
        let texts = [EscalationFailure(.unavailable), .init(.alreadyEscalated), .init(.personal), .init(.notFound)].map(\.text)
        #expect(Set(texts).count == 4)
        #expect(HeadItemActionFailure.gone.text != HeadItemActionFailure.unavailable.text)
    }

    @Test func announcementsNameTheItem() {
        for kind in [ScreenAnnouncement.Kind.itemEscalated, .itemAcknowledged, .replySent] {
            #expect(ScreenAnnouncement(id: 1, kind: kind, subject: "Ledger").designAnnouncement.text.contains("Ledger"))
        }
    }
}
