import ActionsComponent
import DesignSystem
import SwiftUI

struct ActionsScreen<ViewModel: ActionsViewModel>: View {
    let viewModel: ViewModel
    let addAction: any AddAction
    @State private var addRequest: AddActionRequest?

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(ActionsStrings.title))
            .navigationSubtitle(Text(subtitle))
            .dsAddButton(ActionsStrings.add) { addRequest = AddActionRequest(source: nil, dueInDays: 0) }
            .modifier(AddActionPresenter(request: $addRequest, addAction: addAction) { await viewModel.refresh() })
            .dsAnnouncing(viewModel.announcement)
            .task { await viewModel.load() }
    }

    private var subtitle: LocalizedStringResource {
        guard case .loaded(let overview) = viewModel.state, overview.audience == .headOfEngineering else {
            return ActionsStrings.subtitleManager
        }
        return ActionsStrings.subtitleHead
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSLoadingBlock(ActionsStrings.loadingScreen)
        case .failed:
            DSMessage(ActionsStrings.loadFailed) {
                DSButton(ActionsStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let overview):
            if let title = viewModel.failedCompletionTitle {
                DSMessage(ActionsStrings.completeFailed(title)) { EmptyView() }
            }
            if let title = viewModel.failedReopenTitle {
                DSMessage(ActionsStrings.reopenFailed(title)) { EmptyView() }
            }
            if overview.actions.isEmpty {
                DSMessage(ActionsStrings.noActions) { EmptyView() }
            } else if overview.audience == .headOfEngineering {
                openActions(overview)
            } else {
                ForEach(overview.sections) { section in
                    VStack(alignment: .leading, spacing: DSSpacing.x4) {
                        DSSectionHeader(section.group.title)
                        ForEach(section.actions) { action in
                            DSActionRow(
                                title: action.title,
                                source: action.source.text,
                                dueText: action.dueText,
                                tone: action.tone.designTone,
                                completeLabel: action.completeLabel,
                                isCompleting: viewModel.completingIDs.contains(action.id)
                            ) { Task { await viewModel.complete(actionID: action.id) } }
                        }
                    }
                }
            }
            if !overview.done.isEmpty {
                doneActions(overview.done)
            }
        }
    }

    private func doneActions(_ done: [DoneAction]) -> some View {
        DSTable(
            ActionsStrings.sectionDone,
            meta: String(localized: ActionsStrings.metaMostRecentFirst),
            columns: [ActionsStrings.columnAction, ActionsStrings.columnFrom, ActionsStrings.columnDone, ActionsStrings.columnChange]
        ) {
            ForEach(done) { action in
                DSTableRow {
                    DSTableText(action.title, isFirstColumn: true)
                    DSTableText(action.source.text, secondary: true)
                    DSTableText(action.completedText, secondary: true)
                    DSTableButton(
                        ActionsStrings.reopen, accessibilityLabel: action.reopenLabel,
                        isWorking: viewModel.reopeningIDs.contains(action.id)
                    ) { Task { await viewModel.reopen(actionID: action.id) } }
                }
            }
        }
    }

    private func openActions(_ overview: ActionsOverview) -> some View {
        DSTable(
            ActionsStrings.sectionOpen,
            meta: String(localized: ActionsStrings.metaSoonestFirst),
            columns: [ActionsStrings.columnAction, ActionsStrings.columnFrom, ActionsStrings.columnDue]
        ) {
            ForEach(overview.actions) { action in
                DSTableRow {
                    DSTableText(action.title, isFirstColumn: true)
                    DSTableText(action.source.text, secondary: true)
                    if action.tone == .neutral {
                        DSTableText(action.dueText, secondary: true)
                    } else {
                        DSTableStatus(action.dueText, tone: action.tone.designTone)
                    }
                }
            }
        }
    }
}
