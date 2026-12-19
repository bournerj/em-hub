import DesignSystem
import FinanceComponent
import SwiftUI

struct ServiceRecordScreen<ViewModel: ServiceRecordViewModel>: View {
    let viewModel: ViewModel
    let route: ServiceRoute

    var body: some View {
        DSScreen { content }
            .navigationTitle(route.name)
            .navigationSubtitle(subtitle)
            .task { await viewModel.load() }
    }

    private var subtitle: String {
        if case .loaded(let record) = viewModel.state { String(localized: FinanceStrings.recordSubtitle(record.team)) }
        else { "" }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(RecordMetricKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(FinanceStrings.recordLoading)
        case .failed(let failure):
            DSMessage(failure == .notFound ? FinanceStrings.recordGone : FinanceStrings.recordFailed) {
                if failure == .unavailable {
                    DSButton(FinanceStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
                }
            }
        case .loaded(let record):
            DSStatStrip {
                ForEach(record.metrics) { metric in
                    DSStat(
                        label: metric.kind.title,
                        value: metric.measure.text,
                        caption: metric.note.text,
                        tone: metric.tone.designTone
                    )
                }
            }
            DSBarChart(
                title: record.series.recordTitle,
                values: record.series.values,
                startLabel: record.series.firstDay.shortDateText,
                endLabel: record.series.recordEndLabel,
                endTone: record.series.spikeDay == nil ? .neutral : .bad,
                summary: record.series.summary
            )
            if !record.drivers.isEmpty || !record.events.isEmpty {
                HStack(alignment: .top, spacing: DSSpacing.x32) {
                    drivers(record)
                    events(record)
                }
            }
        }
    }

    private func drivers(_ record: ServiceRecord) -> some View {
        DSTable(
            FinanceStrings.sectionDrivers,
            meta: String(localized: FinanceStrings.metaDrivers),
            columns: [FinanceStrings.columnResource, FinanceStrings.columnAverage, FinanceStrings.columnYesterday]
        ) {
            ForEach(record.drivers) { driver in
                DSTableRow {
                    DSTableText(driver.resource, isFirstColumn: true)
                    DSTableText(driver.average.text, secondary: true)
                    if driver.tone == .neutral {
                        DSTableText(driver.yesterday.text, secondary: true)
                    } else {
                        DSTableStatus(driver.yesterday.text, tone: driver.tone.designTone)
                    }
                }
            }
        }
    }

    private func events(_ record: ServiceRecord) -> some View {
        DSTable(
            FinanceStrings.sectionEvents,
            meta: String(localized: FinanceStrings.metaEvents),
            columns: [FinanceStrings.columnEvent, FinanceStrings.columnWhen]
        ) {
            ForEach(record.events) { event in
                DSTableRow {
                    DSTableText(event.text, isFirstColumn: true)
                    DSTableText(event.timeText, secondary: true)
                }
            }
        }
    }
}
