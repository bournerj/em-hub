import DesignSystem
import EMCore
import SecurityComponent
import SwiftUI

/// Security across teams, for the Head of Engineering. Teams are listed
/// alphabetically and never ranked.
struct SecurityRollupScreen<ViewModel: SecurityRollupViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(SecurityStrings.title))
            .navigationSubtitle(Text(SecurityStrings.subtitleRollup))
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(SecurityRollupFigureKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(SecurityStrings.loadingScreen)
        case .failed:
            DSMessage(SecurityStrings.loadFailed) {
                DSButton(SecurityStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let rollup):
            DSStatStrip {
                ForEach(rollup.figures) { figure in
                    DSStat(label: figure.kind.title, value: figure.measure.text, caption: figure.note.text, tone: figure.tone.designTone)
                }
            }
            exposure(rollup)
            audits(rollup)
        }
    }

    private func exposure(_ rollup: SecurityRollup) -> some View {
        DSTable(
            SecurityStrings.sectionExposure,
            meta: String(localized: SecurityStrings.metaOpenToday),
            columns: [
                SecurityStrings.columnTeam, SecurityStrings.columnHigh, SecurityStrings.columnMedium,
                SecurityStrings.columnPastFixDate, SecurityStrings.columnExpiring,
            ]
        ) {
            ForEach(rollup.teams) { team in
                DSTableRow {
                    DSTableText(team.team, isFirstColumn: true)
                    DSTableText(team.high.formatted(), secondary: true)
                    DSTableText(team.medium.formatted(), secondary: true)
                    countCell(team.pastFixDate, tone: team.pastFixTone)
                    countCell(team.expiringIn30Days, tone: team.expiringTone)
                }
            }
        }
    }

    @ViewBuilder
    private func countCell(_ count: Int, tone: Tone) -> some View {
        if tone == .neutral {
            DSTableText(count.formatted(), secondary: true)
        } else {
            DSTableStatus(count.formatted(), tone: tone.designTone)
        }
    }

    private func audits(_ rollup: SecurityRollup) -> some View {
        DSTable(
            SecurityStrings.sectionAudits,
            meta: String(localized: SecurityStrings.metaNext3Months),
            columns: [SecurityStrings.columnItem, SecurityStrings.columnTeams, SecurityStrings.columnDue]
        ) {
            ForEach(rollup.audits) { audit in
                DSTableRow {
                    DSTableText(audit.title, isFirstColumn: true)
                    DSTableText(audit.teamsText, secondary: true)
                    if audit.tone == .neutral {
                        DSTableText(audit.due.shortDateText, secondary: true)
                    } else {
                        DSTableStatus(audit.due.shortDateText, tone: audit.tone.designTone)
                    }
                }
            }
        }
    }
}
