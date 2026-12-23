import DesignSystem
import ServiceComponent
import SwiftUI

struct ServiceScreen<ViewModel: ServiceViewModel>: View {
    let viewModel: ViewModel
    let onAddAction: () -> Void
    let openIncident: (IncidentRoute) -> Void

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(ServiceStrings.title))
            .navigationSubtitle(Text(ServiceStrings.subtitle))
            .dsInspector(hasSelection: viewModel.selectedTicket != nil, onDismiss: { viewModel.select(ticketID: nil) }) {
                if let ticket = viewModel.selectedTicket {
                    TicketPanel(ticket: ticket, onAddAction: onAddAction) { viewModel.select(ticketID: nil) }
                }
            }
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(ServiceMetricKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(ServiceStrings.loadingScreen)
        case .failed:
            DSMessage(ServiceStrings.loadFailed) {
                DSButton(ServiceStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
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
            if let history = overview.uptimeHistory, !history.downtimeMinutes.isEmpty {
                DSBarChart(
                    title: String(localized: ServiceStrings.uptimeChartTitle),
                    values: history.values,
                    startLabel: history.startLabel,
                    endLabel: history.endLabel,
                    summary: history.summary,
                    height: 120
                )
            }
            tickets(overview)
            HStack(alignment: .top, spacing: DSSpacing.x32) {
                incidents(overview)
                onCall(overview)
            }
        }
    }

    private func tickets(_ overview: ServiceOverview) -> some View {
        DSTable(
            ServiceStrings.sectionTickets,
            meta: String(localized: ServiceStrings.metaSortedByTimeLeft),
            columns: [
                ServiceStrings.columnTicket, ServiceStrings.columnPriority,
                ServiceStrings.columnOwner, ServiceStrings.columnSlaLeft,
            ]
        ) {
            ForEach(overview.tickets) { ticket in
                DSTableRow {
                    DSTableLink(ticket.line, isSelected: ticket.id == viewModel.selectedTicketID) {
                        viewModel.select(ticketID: ticket.id)
                    }
                    DSTableText(ticket.priorityText, secondary: true)
                    DSTableText(ticket.ownerText, secondary: true)
                    DSTableStatus(ticket.slaLeft.waitText, tone: ticket.slaTone.designTone)
                }
            }
        }
    }

    private func incidents(_ overview: ServiceOverview) -> some View {
        DSTable(
            ServiceStrings.sectionIncidents,
            meta: String(localized: ServiceStrings.metaLast30Days),
            columns: [ServiceStrings.columnIncident, ServiceStrings.columnSeverity, ServiceStrings.columnActionsOpen]
        ) {
            ForEach(overview.incidents) { incident in
                DSTableRow {
                    DSTableLink(incident.line) {
                        openIncident(IncidentRoute(id: incident.id, title: incident.title, date: incident.date))
                    }
                    DSTableText(incident.severityText, secondary: true)
                    DSTableStatus(incident.actionsOpen.formatted(), tone: incident.actionsOpen > 0 ? .warn : .neutral)
                }
            }
        }
    }

    private func onCall(_ overview: ServiceOverview) -> some View {
        DSTable(
            ServiceStrings.sectionOnCall,
            meta: String(localized: ServiceStrings.pagesOutOfHours(overview.pagesOutOfHoursThisWeek)),
            columns: [ServiceStrings.columnWhen, ServiceStrings.columnPrimary, ServiceStrings.columnSecondary]
        ) {
            ForEach(overview.onCall) { shift in
                DSTableRow {
                    DSTableText(shift.whenText, isFirstColumn: true)
                    DSTableText(shift.primary, secondary: true)
                    DSTableText(shift.secondary, secondary: true)
                }
            }
        }
    }
}

/// The side panel for one support ticket.
struct TicketPanel: View {
    let ticket: SupportTicket
    let onAddAction: () -> Void
    let onClose: () -> Void

    var body: some View {
        DSDetailPanel {
            DSInspectorHeader(eyebrow: ticket.eyebrow, eyebrowTone: ticket.slaTone.designTone, title: ticket.title, onClose: onClose)
            Text(ticket.summary).dsTextStyle(.body)
            DSFactList(ticket.facts)
            if !ticket.activity.isEmpty {
                DSSectionHeader(ServiceStrings.sectionActivity)
                ForEach(ticket.activity) { entry in
                    Text(entry.line).dsTextStyle(.callout, .secondary)
                }
            }
            DSButton(ServiceStrings.addAction, kind: .secondary, action: onAddAction)
        }
    }
}

/// Which incident to show.
struct IncidentRoute: Hashable {
    let id: String
    let title: String
    let date: Date
}
