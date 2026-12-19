import DesignSystem
import EMCore
import EngineeringComponent
import SwiftUI

/// Engineering across teams, for the Head of Engineering. Each team is shown
/// against its own trend, never ranked against another.
struct EngineeringRollupScreen<ViewModel: EngineeringRollupViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(EngineeringStrings.title))
            .navigationSubtitle(Text(EngineeringStrings.subtitleRollup))
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSLoadingBlock(EngineeringStrings.loadingScreen)
        case .failed:
            DSMessage(EngineeringStrings.loadFailed) {
                DSButton(EngineeringStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let rollup):
            DSStatStrip {
                ForEach(rollup.metrics) { metric in
                    DSStat(
                        label: metric.kind.title, value: metric.measure.text(), caption: metric.note.text,
                        tone: metric.tone.designTone
                    )
                }
            }
            performance(rollup)
            techDebt(rollup)
        }
    }

    private func performance(_ rollup: EngineeringRollup) -> some View {
        DSTable(
            EngineeringStrings.sectionPerformanceByTeam,
            meta: String(localized: EngineeringStrings.metaChangeOnPrevious),
            columns: [
                EngineeringStrings.columnTeam, EngineeringStrings.columnLeadTime, EngineeringStrings.columnDeploys,
                EngineeringStrings.columnChangeFailures, EngineeringStrings.columnRecovery, EngineeringStrings.columnDxi,
            ]
        ) {
            ForEach(rollup.teams) { team in
                DSTableRow {
                    DSTableText(team.team, isFirstColumn: true)
                    ForEach(Array(team.metrics.enumerated()), id: \.offset) { _, metric in
                        if metric.tone == .neutral {
                            DSTableText(metric.text, secondary: true)
                        } else {
                            DSTableStatus(metric.text, tone: metric.tone.designTone)
                        }
                    }
                }
            }
        }
    }

    private func techDebt(_ rollup: EngineeringRollup) -> some View {
        DSTable(
            EngineeringStrings.sectionTechDebt,
            meta: String(localized: EngineeringStrings.metaAcrossAllTeams),
            columns: [EngineeringStrings.columnItem, EngineeringStrings.columnTeam, EngineeringStrings.columnDeadline]
        ) {
            ForEach(rollup.techDebt) { item in
                DSTableRow {
                    DSTableText(item.title, isFirstColumn: true)
                    DSTableText(item.team, secondary: true)
                    DSTableStatus(item.deadline.text, tone: item.deadline.tone.designTone)
                }
            }
        }
    }
}
