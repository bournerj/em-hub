import DesignSystem
import EMCore
import FinanceComponent
import SwiftUI

/// Running costs across teams, for the Head of Engineering. Teams are listed
/// alphabetically and never ranked.
struct FinanceRollupScreen<ViewModel: FinanceRollupViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(FinanceStrings.title))
            .navigationSubtitle(Text(subtitle))
            .task { await viewModel.load() }
    }

    private var subtitle: String {
        guard case .loaded(let rollup) = viewModel.state else { return String(localized: FinanceStrings.subtitleLoading) }
        return String(localized: FinanceStrings.subtitleMonth(rollup.month.monthText))
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(FinanceRollupFigureKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(FinanceStrings.loadingScreen)
        case .failed:
            DSMessage(FinanceStrings.loadFailed) {
                DSButton(FinanceStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let rollup):
            DSStatStrip {
                ForEach(FinanceRollupFigureKind.allCases, id: \.self) { kind in
                    DSStat(
                        label: kind.title, value: rollup.value(for: kind), caption: rollup.note(for: kind),
                        tone: rollup.tone(for: kind).designTone
                    )
                }
            }
            spend(rollup)
            spikes(rollup)
        }
    }

    private func spend(_ rollup: FinanceRollup) -> some View {
        DSTable(
            FinanceStrings.sectionSpendByTeam,
            meta: String(localized: FinanceStrings.metaSharedOnce),
            columns: [
                FinanceStrings.columnTeam, FinanceStrings.columnMonthToDate, FinanceStrings.columnForecast,
                FinanceStrings.columnBudget, FinanceStrings.columnDifference,
            ]
        ) {
            ForEach(rollup.teams) { team in
                DSTableRow {
                    DSTableText(team.team, isFirstColumn: true)
                    DSTableText(team.monthToDate.text, secondary: true)
                    DSTableText(team.forecast.text, secondary: true)
                    DSTableText(team.budget.text, secondary: true)
                    DSTableStatus(team.differenceText, tone: team.tone.designTone)
                }
            }
        }
    }

    private func spikes(_ rollup: FinanceRollup) -> some View {
        DSTable(
            FinanceStrings.sectionSpikes,
            meta: String(localized: FinanceStrings.metaThisMonth),
            columns: [
                FinanceStrings.columnService, FinanceStrings.columnTeam, FinanceStrings.columnAboveAverage,
                FinanceStrings.columnExplained,
            ]
        ) {
            ForEach(rollup.spikes) { spike in
                DSTableRow {
                    DSTableText(spike.title, isFirstColumn: true)
                    DSTableText(spike.team, secondary: true)
                    DSTableStatus(spike.aboveAverageText, tone: spike.aboveAverage >= 1 ? .bad : .neutral)
                    if spike.tone == .neutral {
                        DSTableText(spike.explanationText, secondary: true)
                    } else {
                        DSTableStatus(spike.explanationText, tone: spike.tone.designTone)
                    }
                }
            }
        }
    }
}
