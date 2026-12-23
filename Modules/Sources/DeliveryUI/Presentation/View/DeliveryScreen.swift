import DeliveryComponent
import DesignSystem
import SwiftUI

struct DeliveryScreen<ViewModel: DeliveryViewModel>: View {
    let viewModel: ViewModel
    let onAddAction: () -> Void

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(DeliveryStrings.title))
            .navigationSubtitle(subtitle)
            .dsInspector(hasSelection: viewModel.selectedItem != nil, onDismiss: { viewModel.select(itemID: nil) }) {
                if let item = viewModel.selectedItem {
                    WorkItemPanel(item: item, onAddAction: onAddAction) { viewModel.select(itemID: nil) }
                }
            }
            .task { await viewModel.load() }
    }

    private var subtitle: String {
        if case .loaded(let overview) = viewModel.state { overview.sprint.subtitle }
        else { String(localized: DeliveryStrings.subtitleLoading) }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(DeliveryMetricKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(DeliveryStrings.loadingScreen)
        case .failed:
            DSMessage(DeliveryStrings.loadFailed) {
                DSButton(DeliveryStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let overview):
            DSStatStrip {
                ForEach(overview.metrics) { metric in
                    DSStat(
                        label: metric.kind.title,
                        value: metric.measure.text,
                        caption: metric.note.text,
                        tone: metric.tone.designTone
                    )
                }
            }
            board(overview)
            if let history = overview.leadTime, history.medianDays.count > 1 {
                DSBarChart(
                    title: String(localized: DeliveryStrings.leadTimeChartTitle),
                    values: history.values,
                    startLabel: history.startLabel,
                    endLabel: history.endLabel,
                    summary: history.summary,
                    height: 120
                )
            }
            HStack(alignment: .top, spacing: DSSpacing.x32) {
                milestones(overview)
                dependencies(overview)
            }
        }
    }

    private func board(_ overview: DeliveryOverview) -> some View {
        DSBoard {
            ForEach(WorkStatus.allCases, id: \.self) { status in
                DSBoardColumn(status.title) {
                    ForEach(overview.items(in: status)) { item in
                        DSBoardCard(
                            item.cardText,
                            tone: item.isBlocked ? .bad : .neutral,
                            isSelected: item.id == viewModel.selectedItemID
                        ) { viewModel.select(itemID: item.id) }
                    }
                }
            }
        }
    }

    private func milestones(_ overview: DeliveryOverview) -> some View {
        DSTable(
            DeliveryStrings.sectionMilestones,
            meta: String(localized: DeliveryStrings.metaMilestones),
            columns: [DeliveryStrings.columnMilestone, DeliveryStrings.columnTarget, DeliveryStrings.columnForecast]
        ) {
            ForEach(overview.milestones) { milestone in
                DSTableRow {
                    DSTableText(milestone.name, isFirstColumn: true)
                    DSTableText(milestone.target.shortDateText, secondary: true)
                    if milestone.forecastTone == .neutral {
                        DSTableText(milestone.forecast.shortDateText, secondary: true)
                    } else {
                        DSTableStatus(milestone.forecast.shortDateText, tone: milestone.forecastTone.designTone)
                    }
                }
            }
        }
    }

    private func dependencies(_ overview: DeliveryOverview) -> some View {
        DSTable(
            DeliveryStrings.sectionDependencies,
            meta: String(localized: DeliveryStrings.metaDependencies),
            columns: [DeliveryStrings.columnWork, DeliveryStrings.columnWaitingOn, DeliveryStrings.columnAge]
        ) {
            ForEach(overview.dependencies) { dependency in
                DSTableRow {
                    DSTableText(dependency.work, isFirstColumn: true)
                    DSTableText(dependency.waitingOn, secondary: true)
                    DSTableStatus(dependency.age.waitText, tone: dependency.tone.designTone)
                }
            }
        }
    }
}

/// The side panel for one piece of work.
struct WorkItemPanel: View {
    let item: WorkItem
    let onAddAction: () -> Void
    let onClose: () -> Void

    var body: some View {
        DSDetailPanel {
            DSInspectorHeader(
                eyebrow: item.eyebrow,
                eyebrowTone: item.isBlocked ? .bad : .neutral,
                title: item.line,
                onClose: onClose
            )
            if !item.summary.isEmpty { Text(item.summary).dsTextStyle(.body) }
            DSFactList(item.facts)
            ForEach(item.history) { event in
                Text(event.line).dsTextStyle(.callout, .secondary)
            }
            DSButton(DeliveryStrings.addAction, kind: .secondary, action: onAddAction)
        }
    }
}
