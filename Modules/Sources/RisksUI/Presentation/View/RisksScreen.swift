import DesignSystem
import RisksComponent
import SwiftUI

struct RisksScreen<ViewModel: RisksViewModel>: View {
    let viewModel: ViewModel
    let onAddAction: () -> Void

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(RisksStrings.title))
            .navigationSubtitle(Text(subtitle))
            .dsInspector(hasSelection: viewModel.selectedRisk != nil, onDismiss: { viewModel.select(riskID: nil) }) {
                if let risk = viewModel.selectedRisk {
                    RiskPanel(risk: risk, viewModel: viewModel, isHeadOfEngineering: isHeadOfEngineering, onAddAction: onAddAction) {
                        viewModel.select(riskID: nil)
                    }
                }
            }
            .dsAnnouncing(viewModel.announcement)
            .task { await viewModel.load() }
    }

    private var isHeadOfEngineering: Bool {
        guard case .loaded(let overview) = viewModel.state else { return false }
        return overview.audience == .headOfEngineering
    }

    private var subtitle: LocalizedStringResource {
        isHeadOfEngineering ? RisksStrings.subtitleShared : RisksStrings.subtitleTeam
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSLoadingBlock(RisksStrings.loadingScreen)
        case .failed:
            DSMessage(RisksStrings.loadFailed) {
                DSButton(RisksStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let overview):
            if let failure = viewModel.editFailure {
                DSMessage(failure.text) { EmptyView() }
            }
            if overview.audience == .headOfEngineering {
                sharedRisks(overview)
                decisions(overview, showsReason: false)
            } else {
                teamRisks(overview)
                decisions(overview, showsReason: true)
            }
        }
    }

    @ViewBuilder
    private func teamRisks(_ overview: RisksOverview) -> some View {
        if overview.risks.isEmpty {
            DSMessage(RisksStrings.noRisks) { EmptyView() }
        } else {
            DSTable(
                RisksStrings.sectionOpenRisks,
                meta: String(localized: RisksStrings.metaHighestFirst),
                columns: [
                    RisksStrings.columnRisk, RisksStrings.columnLevel, RisksStrings.columnOwner,
                    RisksStrings.columnReview, RisksStrings.columnSharedWithHoE,
                ]
            ) {
                ForEach(overview.risks) { risk in
                    DSTableRow {
                        DSTableLink(risk.title, isSelected: risk.id == viewModel.selectedRiskID) {
                            viewModel.select(riskID: risk.id)
                        }
                        levelCell(risk)
                        DSTableText(risk.owner, secondary: true)
                        DSTableStatus(risk.reviewText, tone: risk.reviewTone.designTone)
                        DSTableText(risk.sharing.text, secondary: true)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func sharedRisks(_ overview: RisksOverview) -> some View {
        if overview.risks.isEmpty {
            DSMessage(RisksStrings.noRisks) { EmptyView() }
        } else {
            DSTable(
                RisksStrings.sectionSharedRisks,
                meta: String(localized: RisksStrings.metaHighestFirst),
                columns: [
                    RisksStrings.columnRisk, RisksStrings.columnTeam, RisksStrings.columnLevel,
                    RisksStrings.columnOwner, RisksStrings.columnReview,
                ]
            ) {
                ForEach(overview.risks) { risk in
                    DSTableRow {
                        DSTableLink(risk.title, isSelected: risk.id == viewModel.selectedRiskID) {
                            viewModel.select(riskID: risk.id)
                        }
                        DSTableText(risk.teamsText, secondary: true)
                        levelCell(risk)
                        DSTableText(risk.owner, secondary: true)
                        DSTableStatus(risk.reviewText, tone: risk.reviewTone.designTone)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func levelCell(_ risk: Risk) -> some View {
        if risk.level.tone == .neutral {
            DSTableText(risk.level.text, secondary: true)
        } else {
            DSTableStatus(risk.level.text, tone: risk.level.tone.designTone)
        }
    }

    @ViewBuilder
    private func decisions(_ overview: RisksOverview, showsReason: Bool) -> some View {
        if overview.decisions.isEmpty {
            DSMessage(RisksStrings.noDecisions) { EmptyView() }
        } else if showsReason {
            DSTable(
                RisksStrings.sectionDecisions,
                meta: String(localized: RisksStrings.metaNewestFirst),
                columns: [RisksStrings.columnDecision, RisksStrings.columnWhy, RisksStrings.columnDate]
            ) {
                ForEach(overview.decisions) { decision in
                    DSTableRow {
                        DSTableText(decision.title, isFirstColumn: true)
                        DSTableText(decision.reason, secondary: true)
                        DSTableText(decision.dateText, secondary: true)
                    }
                }
            }
        } else {
            DSTable(
                RisksStrings.sectionDecisions,
                meta: String(localized: RisksStrings.metaAcrossTeams),
                columns: [RisksStrings.columnDecision, RisksStrings.columnTeam, RisksStrings.columnDate]
            ) {
                ForEach(overview.decisions) { decision in
                    DSTableRow {
                        DSTableText(decision.title, isFirstColumn: true)
                        DSTableText(decision.teamsText, secondary: true)
                        DSTableText(decision.dateText, secondary: true)
                    }
                }
            }
        }
    }
}

/// The side panel for one risk. An engineering manager can change the level and
/// add steps; the Head of Engineering can acknowledge.
struct RiskPanel<ViewModel: RisksViewModel>: View {
    let risk: Risk
    let viewModel: ViewModel
    let isHeadOfEngineering: Bool
    let onAddAction: () -> Void
    let onClose: () -> Void
    @State private var newStep = ""

    private var levelOptions: [(value: RiskLevel, title: LocalizedStringResource)] {
        [(.low, RisksStrings.levelLow), (.medium, RisksStrings.levelMedium), (.high, RisksStrings.levelHigh)]
    }

    var body: some View {
        DSDetailPanel {
            DSInspectorHeader(eyebrow: risk.eyebrow, eyebrowTone: risk.level.tone.designTone, title: risk.title, onClose: onClose)
            Text(risk.summary).dsTextStyle(.body)
            DSFactList(risk.facts)
            if !isHeadOfEngineering {
                DSSectionHeader(RisksStrings.sectionLevel)
                DSSegmentedControl(
                    RisksStrings.sectionLevel, selection: risk.level, options: levelOptions, isWorking: viewModel.isSaving
                ) { level in Task { await viewModel.changeLevel(riskID: risk.id, to: level) } }
            }
            if !risk.mitigationLines.isEmpty {
                DSSectionHeader(RisksStrings.sectionMitigation)
                ForEach(risk.mitigationLines, id: \.self) { line in
                    Text(line).dsTextStyle(.callout, .secondary)
                }
            }
            if isHeadOfEngineering {
                if risk.acknowledged == nil {
                    DSButton(RisksStrings.acknowledge, kind: .secondary, isLoading: viewModel.isSaving) {
                        Task { await viewModel.acknowledge(riskID: risk.id) }
                    }
                }
            } else {
                DSSectionHeader(RisksStrings.sectionAddStep)
                DSTextField(RisksStrings.addStepField, text: $newStep, isWorking: viewModel.isSaving) {
                    let text = newStep
                    Task { if await viewModel.addStep(riskID: risk.id, text: text) { newStep = "" } }
                }
                DSButton(RisksStrings.addAction, kind: .secondary, action: onAddAction)
            }
        }
        .onChange(of: risk.id) { newStep = "" }
    }
}
