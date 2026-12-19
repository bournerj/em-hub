import Observation
import TodayComponent

@Observable
final class RealTodayViewModel: TodayViewModel {
    private(set) var state = TodayScreenState()

    @ObservationIgnored private let observeTodayUseCase: any ObserveToday
    @ObservationIgnored private let refreshTodayUseCase: any RefreshToday
    @ObservationIgnored private let escalateItemUseCase: any EscalateItem
    @ObservationIgnored private let replyToEscalationUseCase: any ReplyToEscalation
    @ObservationIgnored private var announcements = AnnouncementCounter()

    init(
        observeToday: any ObserveToday,
        refreshToday: any RefreshToday,
        escalateItem: any EscalateItem,
        replyToEscalation: any ReplyToEscalation
    ) {
        replyToEscalationUseCase = replyToEscalation
        observeTodayUseCase = observeToday
        refreshTodayUseCase = refreshToday
        escalateItemUseCase = escalateItem
    }

    func observeToday() async {
        for await today in observeTodayUseCase() {
            state.today = today
        }
    }

    func refresh() async {
        await refreshTodayUseCase()
    }

    func select(itemID: String?) {
        guard state.selectedItemID != itemID else { return }
        state.selectedItemID = itemID
        state.note = ""
        state.escalationFailure = nil
        state.reply = ""
        state.replyFailure = nil
    }

    func updateNote(_ note: String) {
        state.note = note
    }

    func escalate() async {
        guard let item = state.selectedItem, !state.isEscalating else { return }
        state.isEscalating = true
        state.escalationFailure = nil
        defer { state.isEscalating = false }
        do {
            try await escalateItemUseCase(itemID: item.id, note: state.note)
            state.note = ""
            state.announcement = announcements.make(.itemEscalated, subject: item.title)
        } catch {
            state.escalationFailure = EscalationFailure(error)
        }
    }

    func updateReply(_ reply: String) {
        state.reply = reply
    }

    func sendReply() async {
        guard let item = state.selectedItem, !state.isReplying else { return }
        state.isReplying = true
        state.replyFailure = nil
        defer { state.isReplying = false }
        do {
            try await replyToEscalationUseCase(itemID: item.id, text: state.reply)
            state.reply = ""
            state.announcement = announcements.make(.replySent, subject: item.title)
        } catch {
            state.replyFailure = HeadItemActionFailure(error)
        }
    }
}
