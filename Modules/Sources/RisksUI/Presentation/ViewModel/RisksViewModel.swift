import DesignSystem
import Foundation
import Observation
import RisksComponent

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable

    /// Loading can only fail one way as far as the user is concerned.
    init(_ error: RisksError) {
        self = .unavailable
    }
}

/// What the Risks and decisions screen needs from its view model.
public protocol RisksViewModel: AnyObject, Observable {
    var state: LoadState<RisksOverview> { get }
    var selectedRiskID: String? { get }
    /// The risk whose panel is open, once the screen has loaded.
    var selectedRisk: Risk? { get }
    /// A change being saved, so the panel's controls show a spinner and ignore input.
    var isSaving: Bool { get }
    /// The last change that couldn't be saved, until the next try.
    var editFailure: RiskEditFailure? { get }
    /// What VoiceOver should say about the last change.
    var announcement: DSAnnouncement? { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
    /// Opens the panel for a risk, or closes it with nil.
    func select(riskID: String?)
    /// Changes how serious a risk is. An engineering manager's own team's risks only.
    func changeLevel(riskID: String, to level: RiskLevel) async
    /// Adds a step to what is being done. Returns whether it was saved, so the
    /// caller can clear what was typed.
    func addStep(riskID: String, text: String) async -> Bool
    /// Says the Head of Engineering has seen a shared or escalated risk.
    func acknowledge(riskID: String) async
}

/// A change that could not be saved, with the title of the risk it was for.
public enum RiskEditFailure: Equatable, Sendable {
    case level(title: String)
    case step(title: String)
    case acknowledge(title: String)
}

@Observable
final class RealRisksViewModel: RisksViewModel {
    private(set) var state: LoadState<RisksOverview> = .loading
    private(set) var selectedRiskID: String?
    private(set) var isSaving = false
    private(set) var editFailure: RiskEditFailure?
    private(set) var announcement: DSAnnouncement?
    @ObservationIgnored private var announcementCount = 0
    @ObservationIgnored private let loadRisks: any LoadRisks
    @ObservationIgnored private let changeRiskLevel: any ChangeRiskLevel
    @ObservationIgnored private let addRiskMitigation: any AddRiskMitigation
    @ObservationIgnored private let acknowledgeRisk: any AcknowledgeRisk

    init(
        loadRisks: any LoadRisks, changeRiskLevel: any ChangeRiskLevel, addRiskMitigation: any AddRiskMitigation,
        acknowledgeRisk: any AcknowledgeRisk
    ) {
        self.loadRisks = loadRisks
        self.changeRiskLevel = changeRiskLevel
        self.addRiskMitigation = addRiskMitigation
        self.acknowledgeRisk = acknowledgeRisk
    }

    var selectedRisk: Risk? {
        guard case .loaded(let overview) = state else { return nil }
        return overview.risks.first { $0.id == selectedRiskID }
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadRisks())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }

    func select(riskID: String?) {
        selectedRiskID = riskID
    }

    func changeLevel(riskID: String, to level: RiskLevel) async {
        guard let risk = editableRisk(riskID), risk.level != level else { return }
        let saved = await save(failure: .level(title: risk.title)) { [changeRiskLevel] () async throws(RisksError) in
            try await changeRiskLevel(id: riskID, to: level)
        }
        if saved { announce(String(localized: RisksStrings.levelChanged(risk.title, level.text))) }
    }

    func addStep(riskID: String, text: String) async -> Bool {
        // Pressing Return in an empty box is not a mistake worth reporting.
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let risk = editableRisk(riskID) else { return false }
        let saved = await save(failure: .step(title: risk.title)) { [addRiskMitigation] () async throws(RisksError) in
            try await addRiskMitigation(id: riskID, step: text)
        }
        if saved { announce(String(localized: RisksStrings.stepAdded(risk.title))) }
        return saved
    }

    func acknowledge(riskID: String) async {
        guard let risk = editableRisk(riskID), risk.acknowledged == nil else { return }
        let saved = await save(failure: .acknowledge(title: risk.title)) { [acknowledgeRisk] () async throws(RisksError) in
            try await acknowledgeRisk(id: riskID)
        }
        if saved { announce(String(localized: RisksStrings.acknowledgedAnnounce(risk.title))) }
    }

    /// The risk with this id, unless a change is already being saved.
    private func editableRisk(_ id: String) -> Risk? {
        guard !isSaving, case .loaded(let overview) = state else { return nil }
        return overview.risks.first { $0.id == id }
    }

    /// Saves a change, then loads again so the list is in its new order. A
    /// failure to save is shown and announced. Returns whether it was saved.
    private func save(failure: RiskEditFailure, _ change: () async throws(RisksError) -> Void) async -> Bool {
        editFailure = nil
        isSaving = true
        defer { isSaving = false }
        do {
            try await change()
        } catch {
            editFailure = failure
            announce(failure.spokenText)
            return false
        }
        // The change is saved; if the fresh copy can't be loaded the screen says so.
        do { state = .loaded(try await loadRisks()) } catch { state = .failed(LoadFailure(error)) }
        return true
    }

    private func announce(_ text: String) {
        announcementCount += 1
        announcement = DSAnnouncement(id: announcementCount, text: text)
    }
}

extension RiskEditFailure {
    /// The sentence shown and spoken for a change that couldn't be saved.
    var text: LocalizedStringResource {
        switch self {
        case .level(let title): RisksStrings.changeLevelFailed(title)
        case .step(let title): RisksStrings.addStepFailed(title)
        case .acknowledge(let title): RisksStrings.acknowledgeFailed(title)
        }
    }

    var spokenText: String { String(localized: text) }
}
