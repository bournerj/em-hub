import EMCore
import AppKit
import RisksComponent
import ScreenTesting
import SwiftUI
import Testing

@testable import RisksUI

private struct Flaky: LoadRisks {
    let real = RisksComponentAssembler(source: .sample(delay: .zero), audience: .headOfEngineering)
    let first = FailOnce()

    func callAsFunction() async throws(RisksError) -> RisksOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadRisks()
    }
}

private struct EmptyLog: LoadRisks {
    let audience: RisksAudience
    func callAsFunction() async throws(RisksError) -> RisksOverview {
        RisksOverview(audience: audience, risks: [], decisions: [])
    }
}

private struct Refuses: ChangeRiskLevel, AddRiskMitigation, AcknowledgeRisk {
    func callAsFunction(id: String, to level: RiskLevel) async throws(RisksError) { throw .unavailable }
    func callAsFunction(id: String, step: String) async throws(RisksError) { throw .unavailable }
    func callAsFunction(id: String) async throws(RisksError) { throw .unavailable }
}

/// The screen as it is drawn, with the component's own made-up data.
@MainActor
struct RisksScreenTests {
    private let manager = RisksComponentAssembler(source: .sample(delay: .zero), audience: .engineeringManager(team: "Payments"))
    private let head = RisksComponentAssembler(source: .sample(delay: .zero), audience: .headOfEngineering)

    private func screen(_ component: RisksComponentAssembler) -> HostedScreen {
        HostedScreen(NavigationStack { RisksUIAssembler(risksComponentAssembler: component).makeRisksScreen {} })
    }

    private func screen(loading load: any LoadRisks) -> HostedScreen {
        HostedScreen(NavigationStack {
            RisksScreen(viewModel: RealRisksViewModel(
                loadRisks: load, changeRiskLevel: Refuses(), addRiskMitigation: Refuses(), acknowledgeRisk: Refuses()
            )) {}
        })
    }

    @Test func aManagerSeesTheirRisksAndWhyDecisionsWereMade() async throws {
        let overview = try await manager.loadRisks()
        let screen = screen(manager)
        try await screen.waitFor(try #require(overview.risks.first).title)
        for risk in overview.risks { #expect(screen.spoken.contains(risk.title)) }
        for decision in overview.decisions { #expect(screen.spoken.contains(decision.reason)) }
    }

    @Test func onlyAManagerCanAddAnActionFromARisk() async throws {
        let risk = try #require(try await manager.loadRisks().risks.first)
        var asked = 0
        let own = HostedScreen(NavigationStack {
            RisksUIAssembler(risksComponentAssembler: manager).makeRisksScreen { asked += 1 }
        })
        try await own.press(risk.title)
        try await own.press("Add action")
        #expect(asked == 1)

        let shared = try #require(try await head.loadRisks().risks.first)
        let heads = screen(head)
        try await heads.press(shared.title)
        try await heads.waitFor("Close panel")
        #expect(!heads.spoken.contains("Add action"))
    }

    @Test func aManagerCanChangeTheLevelAddAStepAndClose() async throws {
        let risk = try #require(try await manager.loadRisks().risks.first { $0.level != .low })
        let screen = screen(manager)
        try await screen.press(risk.title)
        try await screen.waitFor(risk.summary)

        try await screen.press("Low")
        try await screen.waitUntil("it is saved") { try await self.manager.loadRisks().risks.first { $0.id == risk.id }?.level == .low }

        try await screen.type("Call the vendor", submit: true)
        try await screen.waitUntil("it is saved") {
            try await self.manager.loadRisks().risks.first { $0.id == risk.id }?.mitigation.contains { $0.contains("Call the vendor") } == true
        }

        try await screen.press("Close panel")
        try await screen.waitUntilGone(risk.summary)
    }

    @Test func theHeadOfEngineeringCanAcknowledgeARisk() async throws {
        let overview = try await head.loadRisks()
        let risk = try #require(overview.risks.first { $0.acknowledged == nil })
        let screen = screen(head)
        try await screen.press(risk.title)
        try await screen.press(String(localized: RisksStrings.acknowledge))
        try await screen.waitUntil("it is saved") { try await self.head.loadRisks().risks.first { $0.id == risk.id }?.acknowledged != nil }
        for decision in overview.decisions { #expect(screen.spoken.contains(decision.title)) }
    }

    @Test func aChangeThatFailsSaysSo() async throws {
        let risk = try #require(try await head.loadRisks().risks.first { $0.acknowledged == nil })
        let screen = screen(loading: head.loadRisks)
        try await screen.press(risk.title)
        try await screen.press(String(localized: RisksStrings.acknowledge))
        try await screen.waitFor(String(localized: RiskEditFailure.acknowledge(title: risk.title).text))
    }

    @Test(arguments: [RisksAudience.headOfEngineering, .engineeringManager(team: "Payments")])
    func anEmptyLogSaysSo(audience: RisksAudience) async throws {
        try await screen(loading: EmptyLog(audience: audience)).waitFor(
            String(localized: RisksStrings.noRisks), String(localized: RisksStrings.noDecisions)
        )
    }

    @Test func tryAgainLoadsTheLog() async throws {
        let screen = screen(loading: Flaky())
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await head.loadRisks().risks.first).title)
    }

    @Test func draggingThePanelShutClearsTheSelection() async throws {
        let risk = try #require(try await manager.loadRisks().risks.first)
        let screen = screen(manager)
        try await screen.press(risk.title)
        try await screen.waitFor(risk.summary)
        try await screen.dragPanelShut()
        try await screen.waitUntilGone(risk.summary)
        try await screen.waitUntil("nothing is selected") { try !screen.control(risk.title).isSelected }
    }

    /// Otherwise a step half-written for one risk could be saved against another.
    @Test func aHalfWrittenStepIsClearedWhenAnotherRiskIsChosen() async throws {
        let risks = try await manager.loadRisks().risks
        let screen = screen(manager)
        func typed() -> String? { screen.views(NSTextField.self).first { $0.isEditable }?.stringValue }
        try await screen.press(risks[0].title)
        try await screen.waitFor(risks[0].summary)
        try await screen.type("Call the vendor", submit: false)
        try await screen.waitUntil("it is typed") { typed() == "Call the vendor" }
        try await screen.press(risks[1].title)
        try await screen.waitFor(risks[1].summary)
        try await screen.waitUntil("the field is empty") { typed() == "" }
    }

    @Test func eachRoleIsToldWhoseRisksTheseAre() async throws {
        let team = screen(manager), shared = screen(head)
        try await team.waitUntil("it is about the team") { team.subtitle == String(localized: RisksStrings.subtitleTeam) }
        try await shared.waitUntil("it is about what is shared") { shared.subtitle == String(localized: RisksStrings.subtitleShared) }
    }

    @Test func onlyTheChosenRiskIsSelected() async throws {
        for component in [manager, head] {
            let risks = try await component.loadRisks().risks
            let screen = screen(component)
            try await screen.press(risks[0].title)
            try await screen.waitFor(risks[0].summary)
            let selected = try risks.map { try screen.control($0.title).isSelected }
            #expect(selected == risks.map { $0.id == risks[0].id })
        }
    }

    @Test func eachRiskSaysHowHighItIs() async throws {
        let risks = try await manager.loadRisks().risks
        #expect(Set(risks.map(\.level.tone)).count > 1)
        let screen = screen(manager)
        try await screen.waitFor(try #require(risks.first).title)
        for risk in risks {
            #expect(try screen.row(risk.title, columns: 5).first == HostedScreen.status(risk.level.text, risk.level.tone))
        }
    }
}
