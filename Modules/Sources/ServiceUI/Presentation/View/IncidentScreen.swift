import DesignSystem
import ServiceComponent
import SwiftUI

struct IncidentScreen<ViewModel: IncidentViewModel>: View {
    let viewModel: ViewModel
    let route: IncidentRoute
    let onAddAction: () -> Void
    @State private var showsReview = true

    var body: some View {
        DSScreen { content }
            .navigationTitle(route.title)
            .navigationSubtitle(route.date.shortDateText)
            .inspector(isPresented: $showsReview) {
                if case .loaded(let incident) = viewModel.state {
                    ReviewPanel(review: incident.review, onAddAction: onAddAction) { showsReview = false }
                }
            }
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSLoadingBlock(ServiceStrings.loadingIncident)
        case .failed(let failure):
            DSMessage(failure.incidentText) {
                if failure == .unavailable {
                    DSButton(ServiceStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
                }
            }
        case .loaded(let incident):
            stats(incident)
            timeline(incident)
            followUps(incident)
        }
    }

    private func stats(_ incident: IncidentDetail) -> some View {
        DSStatStrip {
            DSStat(
                label: ServiceStrings.statSeverity,
                value: incident.severityText,
                caption: String(localized: incident.isResolved ? ServiceStrings.noteResolved : ServiceStrings.noteOngoing),
                tone: incident.isResolved ? .neutral : .bad
            )
            DSStat(
                label: ServiceStrings.statDuration,
                value: ServiceMeasure.minutes(Int(incident.duration.components.seconds / 60)).text,
                caption: String(localized: ServiceStrings.noteTimeRange(incident.started.timeText, incident.ended.timeText))
            )
            DSStat(
                label: ServiceStrings.statPaymentsAffected,
                value: incident.paymentsAffected.formatted(),
                caption: String(localized: ServiceStrings.noteShareOfPeriod(
                    ServiceMeasure.percent(incident.shareOfPeriod, decimals: 0).text
                )),
                tone: .warn
            )
            DSStat(
                label: ServiceStrings.statActionsOpen,
                value: incident.actionsOpen.formatted(),
                caption: incident.actionsPastDue > 0
                    ? String(localized: ServiceStrings.notePastDue(incident.actionsPastDue)) : "",
                tone: .bad
            )
        }
    }

    private func timeline(_ incident: IncidentDetail) -> some View {
        DSTable(
            ServiceStrings.sectionTimeline,
            meta: incident.started.formatted(.dateTime.day().month(.wide)),
            columns: [ServiceStrings.columnWhatHappened, ServiceStrings.columnTime]
        ) {
            ForEach(incident.timeline) { entry in
                DSTableRow {
                    DSTableText(entry.text, isFirstColumn: true)
                    DSTableText(entry.time.timeText, secondary: true)
                }
            }
        }
    }

    private func followUps(_ incident: IncidentDetail) -> some View {
        DSTable(
            ServiceStrings.sectionFollowUps,
            meta: String(localized: ServiceStrings.metaFromReview),
            columns: [ServiceStrings.columnAction, ServiceStrings.columnOwner, ServiceStrings.columnDue]
        ) {
            ForEach(incident.followUps) { followUp in
                DSTableRow {
                    DSTableText(followUp.title, isFirstColumn: true)
                    DSTableText(followUp.owner, secondary: true)
                    switch followUp.status {
                    case .done:
                        DSTableStatus(String(localized: ServiceStrings.followUpDone), tone: .good)
                    case .open(let due, let isPastDue):
                        if isPastDue {
                            DSTableStatus(due.shortDateText, tone: .bad)
                        } else {
                            DSTableText(due.shortDateText, secondary: true)
                        }
                    }
                }
            }
        }
    }
}

/// The side panel with what the team learned from the incident.
struct ReviewPanel: View {
    let review: IncidentReview
    let onAddAction: () -> Void
    let onClose: () -> Void

    var body: some View {
        DSDetailPanel {
            DSInspectorHeader(
                eyebrow: String(localized: ServiceStrings.reviewEyebrow), eyebrowTone: .neutral,
                title: String(localized: ServiceStrings.reviewTitle), onClose: onClose
            )
            Text(review.summary).dsTextStyle(.body)
            DSFactList([
                DSFact(label: ServiceStrings.factLedBy, value: review.ledBy),
                DSFact(label: ServiceStrings.factService, value: review.service),
                DSFact(
                    label: ServiceStrings.factErrorBudgetUsed,
                    value: ServiceMeasure.percent(review.errorBudgetUsed, decimals: 0).text
                ),
                DSFact(label: ServiceStrings.factSupportTickets, value: review.supportTickets.formatted()),
            ])
            if !review.linked.isEmpty {
                DSSectionHeader(ServiceStrings.sectionLinked)
                ForEach(review.linked, id: \.self) { work in
                    Text(work.text).dsTextStyle(.callout, .secondary)
                }
            }
            DSButton(ServiceStrings.addAction, kind: .secondary, action: onAddAction)
        }
    }
}
