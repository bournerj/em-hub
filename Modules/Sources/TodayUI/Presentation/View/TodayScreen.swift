import DesignSystem
import EMCore
import SwiftUI
import TodayComponent

struct TodayScreen<ViewModel: TodayViewModel>: View {
    let viewModel: ViewModel
    /// Opens the form for a new action in the item's area.
    let onAddAction: (Area) -> Void

    var body: some View {
        DSScreen {
            statStrip
            DSSectionHeader(TodayStrings.needsYou, meta: listSummary)
            list
        }
        .navigationTitle(Text(TodayStrings.title))
        .navigationSubtitle(subtitle)
        .dsInspector(hasSelection: viewModel.state.selectedItem != nil, onDismiss: { viewModel.select(itemID: nil) }) {
            if let item = viewModel.state.selectedItem {
                ItemDetailPanel(viewModel: viewModel, item: item) { onAddAction(item.area) }
            }
        }
        .dsAnnouncing(viewModel.state.announcement?.designAnnouncement)
        .task { await viewModel.observeToday() }
    }

    private var snapshot: TodaySnapshot? {
        if case .loaded(let snapshot) = viewModel.state.today { snapshot } else { nil }
    }

    private var subtitle: String {
        snapshot?.date.formatted(.dateTime.weekday(.wide).day().month(.wide)) ?? ""
    }

    private var listSummary: String {
        guard let snapshot else { return "" }
        return String(localized: TodayStrings.listSummary(
            String(localized: TodayStrings.listItems(snapshot.items.count)),
            String(localized: TodayStrings.listUrgent(snapshot.urgentCount))
        ))
    }

    @ViewBuilder
    private var statStrip: some View {
        switch viewModel.state.today {
        case .loading:
            DSStatStrip {
                ForEach(Area.healthAreas) { DSStat(loadingLabel: $0.title) }
            }
        case .loaded(let snapshot):
            DSStatStrip {
                ForEach(snapshot.stats) { stat in
                    DSStat(
                        label: stat.area.title,
                        value: stat.figure.text,
                        caption: stat.note.text,
                        tone: stat.tone.designTone
                    )
                }
            }
        case .failed:
            EmptyView()
        }
    }

    @ViewBuilder
    private var list: some View {
        switch viewModel.state.today {
        case .loading:
            DSLoadingBlock(TodayStrings.loadingList)
        case .failed:
            DSMessage(TodayStrings.loadFailed) {
                DSButton(TodayStrings.tryAgain, kind: .secondary) { Task { await viewModel.refresh() } }
            }
        case .loaded(let snapshot):
            DSRowList {
                ForEach(snapshot.items) { item in
                    DSRowButton { viewModel.select(itemID: item.id) } content: {
                        DSAttentionRow(
                            badge: item.level.title,
                            badgeTone: item.level.badgeTone,
                            title: item.title,
                            detail: item.detailLine,
                            owner: item.ownerText,
                            age: item.waitingText,
                            isSelected: item.id == viewModel.state.selectedItemID
                        )
                    }
                }
            }
        }
    }
}

struct ItemDetailPanel<ViewModel: TodayViewModel>: View {
    let viewModel: ViewModel
    let item: AttentionItem
    let onAddAction: () -> Void

    var body: some View {
        DSDetailPanel {
            DSInspectorHeader(
                eyebrow: item.eyebrow,
                eyebrowTone: item.level.tone,
                title: item.title
            ) {
                viewModel.select(itemID: nil)
            }
            Text(item.summary).dsTextStyle(.body)
            DSFactList(item.facts.map(\.designFact))
            if item.level == .escalated {
                if item.response?.isAcknowledged == true {
                    DSStatusText(String(localized: TodayStrings.panelAcknowledgedByHead), tone: .good)
                } else {
                    DSStatusText(String(localized: TodayStrings.panelWaitingForHead))
                }
                if let thread = item.response?.thread, !thread.isEmpty {
                    DSThread(TodayStrings.headThread, messages: thread.map { $0.designMessage(viewer: .manager) })
                }
                DSNoteField(
                    TodayStrings.headReplyTitle,
                    prompt: TodayStrings.managerReplyPrompt,
                    text: Binding(get: { viewModel.state.reply }, set: { viewModel.updateReply($0) })
                )
                if let failure = viewModel.state.replyFailure {
                    DSStatusText(failure.text, tone: .bad)
                }
                DSButtonRow {
                    DSButton(TodayStrings.headSendReply, isLoading: viewModel.state.isReplying) {
                        Task { await viewModel.sendReply() }
                    }
                    addActionButton
                }
            } else if item.isPersonal {
                DSStatusText(String(localized: TodayStrings.panelPersonal))
                DSButtonRow { addActionButton }
            } else {
                DSNoteField(
                    TodayStrings.noteTitle,
                    prompt: TodayStrings.notePrompt,
                    text: Binding(
                        get: { viewModel.state.note },
                        set: { viewModel.updateNote($0) }
                    )
                )
                if let failure = viewModel.state.escalationFailure {
                    DSStatusText(failure.text, tone: .bad)
                }
                DSButtonRow {
                    DSButton(TodayStrings.escalate, isLoading: viewModel.state.isEscalating) {
                        Task { await viewModel.escalate() }
                    }
                    addActionButton
                }
            }
        }
    }

    private var addActionButton: some View {
        DSButton(TodayStrings.addAction, kind: .secondary, action: onAddAction)
    }
}
