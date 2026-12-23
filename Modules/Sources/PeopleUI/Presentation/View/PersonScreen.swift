import DesignSystem
import PeopleComponent
import SwiftUI

struct PersonScreen<ViewModel: PersonViewModel>: View {
    let viewModel: ViewModel
    let route: PersonRoute
    let onAddAction: () -> Void
    @State private var showsPanel = true

    var body: some View {
        DSScreen { content }
            .navigationTitle(route.name)
            .navigationSubtitle(subtitle)
            .inspector(isPresented: $showsPanel) {
                if case .loaded(let person) = viewModel.state {
                    PersonPanel(person: person, onAddAction: onAddAction) { showsPanel = false }
                }
            }
            .task { await viewModel.load() }
    }

    private var subtitle: String {
        if case .loaded(let person) = viewModel.state { person.subtitle } else { "" }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(PersonMetricKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(PeopleStrings.recordLoading)
        case .failed(.notPermitted):
            DSMessage(PeopleStrings.notPermitted) { EmptyView() }
        case .failed(let failure):
            DSMessage(failure == .notFound ? PeopleStrings.recordGone : PeopleStrings.recordFailed) {
                if failure == .unavailable {
                    DSButton(PeopleStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
                }
            }
        case .loaded(let person):
            DSStatStrip {
                ForEach(person.metrics) { metric in
                    DSStat(
                        label: metric.kind.title,
                        value: metric.measure.text,
                        caption: metric.note.text,
                        tone: metric.tone.designTone
                    )
                }
            }
            growthPlan(person)
            notes(person)
            if !person.work.isEmpty { work(person) }
        }
    }

    private func growthPlan(_ person: Person) -> some View {
        DSTable(
            PeopleStrings.sectionGrowthPlan,
            meta: String(localized: PeopleStrings.metaGrowthPlan(person.growthPlanAgreed.longDateText)),
            columns: [PeopleStrings.columnGoal, PeopleStrings.columnBy, PeopleStrings.columnStatus]
        ) {
            ForEach(person.growthPlan) { goal in
                DSTableRow {
                    DSTableText(goal.title, isFirstColumn: true)
                    DSTableText(goal.by.monthShortText, secondary: true)
                    if goal.tone == .neutral {
                        DSTableText(goal.status.text, secondary: true)
                    } else {
                        DSTableStatus(goal.status.text, tone: goal.tone.designTone)
                    }
                }
            }
        }
    }

    private func notes(_ person: Person) -> some View {
        DSTable(
            PeopleStrings.sectionNotes,
            meta: String(localized: PeopleStrings.metaNotes),
            columns: [PeopleStrings.columnNote, PeopleStrings.columnDate]
        ) {
            ForEach(person.notes) { note in
                DSTableRow {
                    DSTableText(note.text, isFirstColumn: true)
                    DSTableText(note.date.shortDateText, secondary: true)
                }
            }
        }
    }

    private func work(_ person: Person) -> some View {
        DSTable(
            PeopleStrings.sectionWork,
            meta: String(localized: PeopleStrings.metaWork),
            columns: [PeopleStrings.columnItem, PeopleStrings.columnStatus]
        ) {
            ForEach(person.work) { item in
                DSTableRow {
                    DSTableText(item.title, isFirstColumn: true)
                    if item.tone == .neutral {
                        DSTableText(item.statusText, secondary: true)
                    } else {
                        DSTableStatus(item.statusText, tone: item.tone.designTone)
                    }
                }
            }
        }
    }
}

/// The side panel beside a person's record: what the manager has agreed to do.
struct PersonPanel: View {
    let person: Person
    let onAddAction: () -> Void
    let onClose: () -> Void

    var body: some View {
        DSDetailPanel {
            DSInspectorHeader(
                eyebrow: String(localized: PeopleStrings.privateToYou),
                eyebrowTone: .neutral,
                title: person.panelTitle,
                onClose: onClose
            )
            if !person.summary.isEmpty { Text(person.summary).dsTextStyle(.body) }
            DSFactList(person.facts)
            if !person.actions.isEmpty {
                DSSectionHeader(PeopleStrings.sectionOpenActions)
                ForEach(person.actions) { action in
                    Text(action.line).dsTextStyle(.callout, .secondary)
                }
            }
            DSButton(PeopleStrings.addAction, kind: .secondary, action: onAddAction)
        }
    }
}
