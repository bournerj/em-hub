import DesignSystem
import FinanceComponent
import SwiftUI

struct FinanceScreen<ViewModel: FinanceViewModel>: View {
    let viewModel: ViewModel
    let openService: (ServiceRoute) -> Void

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(FinanceStrings.title))
            .navigationSubtitle(subtitle)
            .task { await viewModel.load() }
    }

    private var subtitle: String {
        if case .loaded(let overview) = viewModel.state {
            String(localized: FinanceStrings.subtitleMonth(overview.month.monthText))
        } else {
            String(localized: FinanceStrings.subtitleLoading)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(FinanceMetricKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(FinanceStrings.loadingScreen)
        case .failed:
            DSMessage(FinanceStrings.loadFailed) {
                DSButton(FinanceStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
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
            DSBarChart(
                title: String(localized: FinanceStrings.chartTitle),
                values: overview.series.values,
                startLabel: overview.series.firstDay.shortDateText,
                endLabel: overview.series.endLabel,
                endTone: overview.series.spikeDay == nil ? .neutral : .bad,
                summary: overview.series.summary
            )
            if let trend = overview.trend, trend.months.count > 1 {
                DSBarChart(
                    title: String(localized: FinanceStrings.trendTitle),
                    values: trend.values,
                    startLabel: trend.startLabel,
                    endLabel: trend.endLabel,
                    endTone: trend.tone.designTone,
                    summary: trend.summary
                )
            }
            HStack(alignment: .top, spacing: DSSpacing.x32) {
                services(overview)
                licences(overview)
            }
        }
    }

    private func services(_ overview: FinanceOverview) -> some View {
        DSTable(
            FinanceStrings.sectionServices,
            meta: String(localized: FinanceStrings.metaServices(overview.services.count)),
            columns: [
                FinanceStrings.columnService, FinanceStrings.columnAverage,
                FinanceStrings.columnYesterday, FinanceStrings.columnMonth,
            ]
        ) {
            ForEach(overview.services) { service in
                DSTableRow {
                    DSTableLink(service.name) { openService(ServiceRoute(id: service.id, name: service.name)) }
                    DSTableText(service.average.text, secondary: true)
                    if service.tone == .neutral {
                        DSTableText(service.yesterday.text, secondary: true)
                    } else {
                        DSTableStatus(service.yesterday.text, tone: service.tone.designTone)
                    }
                    DSTableText(service.monthToDate.text, secondary: true)
                }
            }
        }
    }

    private func licences(_ overview: FinanceOverview) -> some View {
        DSTable(
            FinanceStrings.sectionLicences,
            meta: String(localized: FinanceStrings.metaLicences),
            columns: [FinanceStrings.columnProduct, FinanceStrings.columnYearly, FinanceStrings.columnRenews]
        ) {
            ForEach(overview.licences) { licence in
                DSTableRow {
                    DSTableText(licence.product, isFirstColumn: true)
                    DSTableText(licence.yearly.text, secondary: true)
                    if licence.tone == .neutral {
                        DSTableText(licence.renews.shortDateText, secondary: true)
                    } else {
                        DSTableStatus(licence.renews.shortDateText, tone: licence.tone.designTone)
                    }
                }
            }
        }
    }
}

/// Which service to show.
struct ServiceRoute: Hashable {
    let id: String
    let name: String
}
