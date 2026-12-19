import DesignSystem
import EMCore
import PeopleComponent
import SwiftUI

/// People across teams, for the Head of Engineering: totals only, never names.
struct PeopleRollupScreen<ViewModel: PeopleRollupViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(PeopleStrings.title))
            .navigationSubtitle(Text(PeopleStrings.subtitleRollup))
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(PeopleRollupFigureKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(PeopleStrings.loadingScreen)
        case .failed:
            DSMessage(PeopleStrings.loadFailed) {
                DSButton(PeopleStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let rollup):
            DSStatStrip {
                ForEach(PeopleRollupFigureKind.allCases, id: \.self) { kind in
                    DSStat(
                        label: kind.title, value: rollup.value(for: kind), caption: rollup.note(for: kind),
                        tone: rollup.tone(for: kind).designTone
                    )
                }
            }
            teams(rollup)
            gaps(rollup)
        }
    }

    private func teams(_ rollup: PeopleRollup) -> some View {
        DSTable(
            PeopleStrings.sectionTeams,
            meta: String(localized: PeopleStrings.metaHeadcountAndSkills),
            columns: [
                PeopleStrings.columnTeam, PeopleStrings.columnSize, PeopleStrings.columnOpenRoles,
                PeopleStrings.columnSpecialisms, PeopleStrings.columnCapacity,
            ]
        ) {
            ForEach(rollup.teams) { team in
                DSTableRow {
                    DSTableText(team.team, isFirstColumn: true)
                    DSTableText(team.size.formatted(), secondary: true)
                    DSTableText(team.openRoles.formatted(), secondary: true)
                    DSTableText(team.specialisms.formatted(.list(type: .and)), secondary: true)
                    if team.capacityTone == .neutral {
                        DSTableText(team.capacityText, secondary: true)
                    } else {
                        DSTableStatus(team.capacityText, tone: team.capacityTone.designTone)
                    }
                }
            }
        }
    }

    private func gaps(_ rollup: PeopleRollup) -> some View {
        DSTable(
            PeopleStrings.sectionGaps,
            meta: String(localized: PeopleStrings.metaNoNames),
            columns: [PeopleStrings.columnTeam, PeopleStrings.columnCriticalRolesWithoutSuccessor]
        ) {
            ForEach(rollup.gaps) { gap in
                DSTableRow {
                    DSTableText(gap.team, isFirstColumn: true)
                    DSTableStatus(gap.count.formatted(), tone: .bad)
                }
            }
        }
    }
}
