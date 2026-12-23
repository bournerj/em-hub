import ActionsComponent
import DesignSystem
import Foundation
import Observation

/// Asks for the form for a new action, and says what it starts with.
public struct AddActionRequest: Identifiable, Equatable {
    public let id = UUID()
    /// Where the action comes from, or nil to let the person choose.
    public let source: ActionSource?
    /// How many days from today it is due, until the person changes it.
    public let dueInDays: Int

    public init(source: ActionSource?, dueInDays: Int) {
        self.source = source
        self.dueInDays = dueInDays
    }
}

/// What the form for a new action needs from its view model.
public protocol AddActionViewModel: AnyObject, Observable {
    var title: String { get set }
    var source: ActionSource? { get set }
    var due: Date { get set }
    /// Today: an action can't be due before it is added.
    var earliestDue: Date { get }
    /// What can be chosen, in the order of the sidebar.
    var sources: [ActionSource] { get }
    /// These say what to put right, once the person has tried to add it.
    var isTitleMissing: Bool { get }
    var isSourceMissing: Bool { get }
    var isSaving: Bool { get }
    var saveFailed: Bool { get }
    /// What VoiceOver should say is wrong.
    var announcement: DSAnnouncement? { get }
    /// Adds the action. Returns its title once it is saved, or nil if something
    /// is missing or it couldn't be saved.
    func save() async -> String?
}

@Observable
final class RealAddActionViewModel: AddActionViewModel {
    var title = ""
    var source: ActionSource?
    var due: Date
    let earliestDue: Date
    let sources: [ActionSource]
    private(set) var isSaving = false
    private(set) var saveFailed = false
    private(set) var announcement: DSAnnouncement?
    private var hasTried = false
    @ObservationIgnored private var announcementCount = 0
    @ObservationIgnored private let addAction: any AddAction

    init(request: AddActionRequest, addAction: any AddAction, now: Date = .now) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        earliestDue = today
        due = calendar.date(byAdding: .day, value: request.dueInDays, to: today)!
        source = request.source
        // Only an escalation can lead to an action from one, so it isn't offered elsewhere.
        sources = ActionArea.allCases.map { .area($0) } + (request.source == .escalation ? [.escalation] : [])
        self.addAction = addAction
    }

    var isTitleMissing: Bool { hasTried && NewAction.cleaned(title) == nil }
    var isSourceMissing: Bool { hasTried && source == nil }

    func save() async -> String? {
        guard !isSaving else { return nil }
        hasTried = true
        saveFailed = false
        guard let source, let action = NewAction(title: title, source: source, due: due) else {
            announce([
                isTitleMissing ? ActionsStrings.addTitleMissing : nil, isSourceMissing ? ActionsStrings.addAreaMissing : nil,
            ].compactMap { $0 })
            return nil
        }
        isSaving = true
        defer { isSaving = false }
        do {
            try await addAction(action)
            return action.title
        } catch {
            saveFailed = true
            announce([ActionsStrings.addFailed])
            return nil
        }
    }

    private func announce(_ problems: [LocalizedStringResource]) {
        announcementCount += 1
        announcement = DSAnnouncement(id: announcementCount, text: problems.map { String(localized: $0) }.joined(separator: " "))
    }
}
