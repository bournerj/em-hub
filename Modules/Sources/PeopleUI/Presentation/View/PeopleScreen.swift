import DesignSystem
import PeopleComponent
import SwiftUI

struct PeopleScreen<ViewModel: PeopleViewModel>: View {
    let viewModel: ViewModel
    let openPerson: (PersonRoute) -> Void

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(PeopleStrings.title))
            .navigationSubtitle(Text(PeopleStrings.privateToYou))
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(PeopleMetricKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(PeopleStrings.loadingScreen)
        case .failed(.notPermitted):
            DSMessage(PeopleStrings.notPermitted) { EmptyView() }
        case .failed:
            DSMessage(PeopleStrings.loadFailed) {
                DSButton(PeopleStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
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
            people(overview)
            HStack(alignment: .top, spacing: DSSpacing.x32) {
                succession(overview)
                hiring(overview)
            }
        }
    }

    private func people(_ overview: PeopleOverview) -> some View {
        DSTable(
            PeopleStrings.sectionPeople,
            meta: String(localized: PeopleStrings.privateToYou),
            columns: [
                PeopleStrings.columnName, PeopleStrings.columnRole, PeopleStrings.columnSpecialism,
                PeopleStrings.columnGrowthGoal, PeopleStrings.columnLastOneToOne, PeopleStrings.columnLeave,
            ]
        ) {
            ForEach(overview.people) { person in
                DSTableRow {
                    DSTableLink(person.name) { openPerson(PersonRoute(id: person.id, name: person.name)) }
                    DSTableText(person.role, secondary: true)
                    DSTableText(person.specialism, secondary: true)
                    DSTableText(person.growthGoal, secondary: true)
                    if person.oneToOneTone == .neutral {
                        DSTableText(person.lastOneToOne.shortDateText, secondary: true)
                    } else {
                        DSTableStatus(person.lastOneToOne.shortDateText, tone: person.oneToOneTone.designTone)
                    }
                    DSTableText(person.leaveText, secondary: true)
                }
            }
        }
    }

    private func succession(_ overview: PeopleOverview) -> some View {
        DSTable(
            PeopleStrings.sectionSuccession,
            meta: String(localized: PeopleStrings.metaSuccession),
            columns: [PeopleStrings.columnCriticalRole, PeopleStrings.columnSuccessor, PeopleStrings.columnReady]
        ) {
            ForEach(overview.succession) { role in
                DSTableRow {
                    DSTableText(role.role, isFirstColumn: true)
                    if role.isGap {
                        DSTableStatus(role.successorText, tone: .bad)
                        DSTableStatus(role.readyText, tone: .bad)
                    } else {
                        DSTableText(role.successorText, secondary: true)
                        DSTableText(role.readyText, secondary: true)
                    }
                }
            }
        }
    }

    private func hiring(_ overview: PeopleOverview) -> some View {
        DSTable(
            PeopleStrings.sectionHiring,
            meta: String(localized: PeopleStrings.noteOpenRoles(overview.openRoles)),
            columns: [PeopleStrings.columnStage, PeopleStrings.columnCandidates]
        ) {
            ForEach(overview.hiring) { stage in
                DSTableRow {
                    DSTableText(String(localized: stage.kind.title), isFirstColumn: true)
                    DSTableText(stage.candidates.formatted(), secondary: true)
                }
            }
        }
    }
}

/// Which person to show.
struct PersonRoute: Hashable {
    let id: String
    let name: String
}
