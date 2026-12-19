import DeliveryComponent
import DesignSystem
import SwiftUI

/// The roadmap and dependencies across teams, for the Head of Engineering.
/// Teams are listed alphabetically and never ranked.
struct DeliveryRollupScreen<ViewModel: DeliveryRollupViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(DeliveryStrings.title))
            .navigationSubtitle(Text(DeliveryStrings.subtitleRollup))
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSLoadingBlock(DeliveryStrings.loadingScreen)
        case .failed:
            DSMessage(DeliveryStrings.loadFailed) {
                DSButton(DeliveryStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let rollup):
            roadmap(rollup)
            dependencies(rollup)
        }
    }

    private func roadmap(_ rollup: DeliveryRollup) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            HStack(alignment: .firstTextBaseline) {
                Text(DeliveryStrings.sectionRoadmap).dsTextStyle(.headline).accessibilityAddTraits(.isHeader)
                Spacer()
                Text(rollup.rangeText).dsTextStyle(.callout, .secondary)
            }
            DSRoadmap(
                months: rollup.axisMonths,
                lanes: rollup.lanes.map { lane in
                    DSRoadmapLane(
                        id: lane.id, label: lane.team,
                        bars: lane.bars.map { bar in
                            DSRoadmapBar(
                                id: bar.id, title: bar.text, spoken: bar.spokenText,
                                start: rollup.fraction(of: bar.start), end: rollup.fraction(of: bar.end),
                                tone: bar.tone.designTone
                            )
                        }
                    )
                }
            )
        }
    }

    private func dependencies(_ rollup: DeliveryRollup) -> some View {
        DSTable(
            DeliveryStrings.sectionCrossTeam,
            meta: String(localized: DeliveryStrings.metaOldestFirst),
            columns: [
                DeliveryStrings.columnWork, DeliveryStrings.columnTeam, DeliveryStrings.columnWaitingOn,
                DeliveryStrings.columnAge,
            ]
        ) {
            ForEach(rollup.dependencies) { dependency in
                DSTableRow {
                    DSTableText(dependency.work, isFirstColumn: true)
                    DSTableText(dependency.team, secondary: true)
                    DSTableText(dependency.waitingOn, secondary: true)
                    if dependency.tone == .neutral {
                        DSTableText(dependency.age.waitText, secondary: true)
                    } else {
                        DSTableStatus(dependency.age.waitText, tone: dependency.tone.designTone)
                    }
                }
            }
        }
    }
}
