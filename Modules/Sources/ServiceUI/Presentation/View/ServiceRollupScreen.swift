import DesignSystem
import EMCore
import ServiceComponent
import SwiftUI

/// Service health across teams, for the Head of Engineering. Teams are listed
/// alphabetically and never ranked.
struct ServiceRollupScreen<ViewModel: ServiceRollupViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(ServiceStrings.title))
            .navigationSubtitle(Text(ServiceStrings.subtitleRollup))
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(ServiceRollupFigureKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(ServiceStrings.loadingScreen)
        case .failed:
            DSMessage(ServiceStrings.loadFailed) {
                DSButton(ServiceStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let rollup):
            DSStatStrip {
                ForEach(rollup.figures) { figure in
                    DSStat(label: figure.kind.title, value: figure.measure.text, caption: figure.note.text, tone: figure.tone.designTone)
                }
            }
            health(rollup)
            incidents(rollup)
        }
    }

    private func health(_ rollup: ServiceRollup) -> some View {
        DSTable(
            ServiceStrings.sectionHealthByTeam,
            meta: String(localized: ServiceStrings.metaLast30Days),
            columns: [
                ServiceStrings.columnTeam, ServiceStrings.columnWithinSla, ServiceStrings.columnUptime,
                ServiceStrings.columnErrorBudget, ServiceStrings.columnOutOfHoursPages,
            ]
        ) {
            ForEach(rollup.teams) { team in
                DSTableRow {
                    DSTableText(team.team, isFirstColumn: true)
                    cell(ServiceMeasure.percent(team.withinSla, decimals: 0).text, tone: team.slaTone)
                    cell(ServiceMeasure.percent(team.uptime, decimals: 2).text, tone: team.uptimeTone)
                    cell(ServiceMeasure.percent(team.errorBudgetLeft, decimals: 0).text, tone: team.budgetTone)
                    cell(team.outOfHoursPages.formatted(), tone: team.pagesTone)
                }
            }
        }
    }

    @ViewBuilder
    private func cell(_ text: String, tone: Tone) -> some View {
        if tone == .neutral {
            DSTableText(text, secondary: true)
        } else {
            DSTableStatus(text, tone: tone.designTone)
        }
    }

    private func incidents(_ rollup: ServiceRollup) -> some View {
        DSTable(
            ServiceStrings.sectionMajorIncidents,
            meta: String(localized: ServiceStrings.metaSeverity1And2),
            columns: [
                ServiceStrings.columnIncident, ServiceStrings.columnTeam, ServiceStrings.columnSeverity,
                ServiceStrings.columnActionsOpen,
            ]
        ) {
            ForEach(rollup.incidents) { entry in
                DSTableRow {
                    DSTableText(entry.incident.line, isFirstColumn: true)
                    DSTableText(entry.team, secondary: true)
                    DSTableText(entry.incident.severityText, secondary: true)
                    cell(entry.incident.actionsOpen.formatted(), tone: entry.actionsTone)
                }
            }
        }
    }
}
