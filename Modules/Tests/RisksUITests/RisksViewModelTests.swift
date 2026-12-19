import Foundation
import RisksComponent
import Testing

@testable import RisksUI

private struct StubLoadRisks: LoadRisks {
    var result: Result<RisksOverview, RisksError>

    func callAsFunction() async throws(RisksError) -> RisksOverview {
        try result.get()
    }
}

/// Remembers what it was asked to save, and fails when told to.
private final class Edits: ChangeRiskLevel, AddRiskMitigation, AcknowledgeRisk, @unchecked Sendable {
    var fails = false
    var levels: [String] = []
    var steps: [String] = []
    var acknowledged: [String] = []
    /// What a reload returns after a save, so a test can show the list changing.
    var afterSave: (() -> Void)?

    func callAsFunction(id: String, to level: RiskLevel) async throws(RisksError) {
        if fails { throw .unavailable }
        levels.append("\(id):\(level)")
        afterSave?()
    }

    func callAsFunction(id: String, step: String) async throws(RisksError) {
        if fails { throw .unavailable }
        steps.append("\(id):\(step)")
        afterSave?()
    }

    func callAsFunction(id: String) async throws(RisksError) {
        if fails { throw .unavailable }
        acknowledged.append(id)
        afterSave?()
    }
}

private final class MutableLoadRisks: LoadRisks, @unchecked Sendable {
    var overview: RisksOverview
    init(_ overview: RisksOverview) { self.overview = overview }

    func callAsFunction() async throws(RisksError) -> RisksOverview { overview }
}

@MainActor
private func make(_ result: Result<RisksOverview, RisksError> = .success(overview), edits: Edits = Edits()) -> RealRisksViewModel {
    RealRisksViewModel(
        loadRisks: StubLoadRisks(result: result), changeRiskLevel: edits, addRiskMitigation: edits, acknowledgeRisk: edits
    )
}

private let risk = Risk(
    id: "r1", title: "Title", summary: "s", level: .high, owner: "o", teams: ["Payments"], sharing: .escalated,
    raised: .distantPast, review: .distantPast, reviewIn: .seconds(86400), service: nil, mitigation: [], acknowledged: nil
)
private let overview = RisksOverview(audience: .engineeringManager(team: "Payments"), risks: [risk], decisions: [])

@MainActor
struct RisksViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = make()
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailure() async {
        let viewModel = make(.failure(.unavailable))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = make()
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func selectingARiskOpensItsPanelAndNilClosesIt() async {
        let viewModel = make()
        await viewModel.load()
        viewModel.select(riskID: "r1")
        #expect(viewModel.selectedRisk == risk)
        viewModel.select(riskID: nil)
        #expect(viewModel.selectedRisk == nil)
    }

    @Test func changingTheLevelSavesAndAnnouncesIt() async {
        let edits = Edits()
        let viewModel = make(edits: edits)
        await viewModel.load()
        await viewModel.changeLevel(riskID: "r1", to: .low)
        #expect(edits.levels == ["r1:low"])
        #expect(viewModel.announcement?.text == "Title is now Low")
        #expect(viewModel.editFailure == nil)
        #expect(!viewModel.isSaving)
    }

    @Test func theListIsLoadedAgainAfterASave() async {
        let edits = Edits()
        let load = MutableLoadRisks(overview)
        let changed = Risk(
            id: "r1", title: "Title", summary: "s", level: .low, owner: "o", teams: ["Payments"], sharing: .escalated,
            raised: .distantPast, review: .distantPast, reviewIn: .seconds(86400), service: nil, mitigation: [], acknowledged: nil
        )
        let after = RisksOverview(audience: .engineeringManager(team: "Payments"), risks: [changed], decisions: [])
        edits.afterSave = { load.overview = after }
        let viewModel = RealRisksViewModel(loadRisks: load, changeRiskLevel: edits, addRiskMitigation: edits, acknowledgeRisk: edits)
        await viewModel.load()
        await viewModel.changeLevel(riskID: "r1", to: .low)
        #expect(viewModel.state == .loaded(after))
    }

    @Test func choosingTheCurrentLevelDoesNothing() async {
        let edits = Edits()
        let viewModel = make(edits: edits)
        await viewModel.load()
        await viewModel.changeLevel(riskID: "r1", to: .high)
        #expect(edits.levels.isEmpty)
        #expect(viewModel.announcement == nil)
    }

    @Test func aFailedLevelChangeSaysSoAndKeepsTheList() async {
        let edits = Edits()
        edits.fails = true
        let viewModel = make(edits: edits)
        await viewModel.load()
        await viewModel.changeLevel(riskID: "r1", to: .low)
        #expect(viewModel.editFailure == .level(title: "Title"))
        #expect(viewModel.announcement?.text == "Couldn't change the level of: Title")
        #expect(viewModel.state == .loaded(overview))
        #expect(!viewModel.isSaving)
    }

    @Test func addingAStepSavesAndReportsSuccess() async {
        let edits = Edits()
        let viewModel = make(edits: edits)
        await viewModel.load()
        let saved = await viewModel.addStep(riskID: "r1", text: "Call the vendor")
        #expect(saved)
        #expect(edits.steps == ["r1:Call the vendor"])
        #expect(viewModel.announcement?.text == "Step added to: Title")
    }

    @Test func aFailedStepReportsFailureSoTheTextIsKept() async {
        let edits = Edits()
        edits.fails = true
        let viewModel = make(edits: edits)
        await viewModel.load()
        let saved = await viewModel.addStep(riskID: "r1", text: "Call the vendor")
        #expect(!saved)
        #expect(viewModel.editFailure == .step(title: "Title"))
    }

    @Test func anEmptyStepIsIgnoredWithoutAnError() async {
        let edits = Edits()
        let viewModel = make(edits: edits)
        await viewModel.load()
        let saved = await viewModel.addStep(riskID: "r1", text: "  \n")
        #expect(!saved)
        #expect(edits.steps.isEmpty)
        #expect(viewModel.editFailure == nil)
        #expect(viewModel.announcement == nil)
    }

    @Test func acknowledgingSavesAndAnnouncesIt() async {
        let edits = Edits()
        let viewModel = make(edits: edits)
        await viewModel.load()
        await viewModel.acknowledge(riskID: "r1")
        #expect(edits.acknowledged == ["r1"])
        #expect(viewModel.announcement?.text == "Acknowledged: Title")
    }

    @Test func aFailedAcknowledgementSaysSo() async {
        let edits = Edits()
        edits.fails = true
        let viewModel = make(edits: edits)
        await viewModel.load()
        await viewModel.acknowledge(riskID: "r1")
        #expect(viewModel.editFailure == .acknowledge(title: "Title"))
    }

    @Test func anAlreadyAcknowledgedRiskIsNotAcknowledgedAgain() async {
        let edits = Edits()
        let seen = Risk(
            id: "r2", title: "Seen", summary: "s", level: .low, owner: "o", teams: ["Payments"], sharing: .shared,
            raised: .distantPast, review: .distantPast, reviewIn: .seconds(86400), service: nil, mitigation: [], acknowledged: .now
        )
        let viewModel = make(.success(RisksOverview(audience: .headOfEngineering, risks: [seen], decisions: [])), edits: edits)
        await viewModel.load()
        await viewModel.acknowledge(riskID: "r2")
        #expect(edits.acknowledged.isEmpty)
    }

    @Test func aNewChangeClearsAnOldFailure() async {
        let edits = Edits()
        edits.fails = true
        let viewModel = make(edits: edits)
        await viewModel.load()
        await viewModel.acknowledge(riskID: "r1")
        edits.fails = false
        await viewModel.changeLevel(riskID: "r1", to: .low)
        #expect(viewModel.editFailure == nil)
    }

    @Test func changesToAnUnknownRiskDoNothing() async {
        let edits = Edits()
        let viewModel = make(edits: edits)
        await viewModel.load()
        await viewModel.changeLevel(riskID: "nope", to: .low)
        await viewModel.acknowledge(riskID: "nope")
        #expect(edits.levels.isEmpty && edits.acknowledged.isEmpty)
    }
}
