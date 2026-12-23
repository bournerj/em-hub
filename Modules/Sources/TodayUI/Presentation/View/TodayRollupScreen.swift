import DesignSystem
import EMCore
import SwiftUI
import TodayComponent

/// The Head of Engineering's Today: what needs them, then how each team is
/// doing. Teams are listed alphabetically and never ranked.
struct TodayRollupScreen<ViewModel: TodayRollupViewModel>: View {
    let viewModel: ViewModel
    /// Opens the form for a new action that comes from an escalation.
    let onAddAction: () -> Void

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(TodayStrings.title))
            .navigationSubtitle(subtitle)
            .dsInspector(hasSelection: viewModel.selectedItem != nil, onDismiss: { viewModel.select(itemID: nil) }) {
                if let item = viewModel.selectedItem {
                    HeadItemPanel(viewModel: viewModel, item: item, onAddAction: onAddAction)
                }
            }
            .dsAnnouncing(viewModel.announcement?.designAnnouncement)
            .task { await viewModel.load() }
    }

    private var subtitle: String {
        guard case .loaded(let rollup) = viewModel.state else { return "" }
        return rollup.date.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSLoadingBlock(TodayStrings.loadingList)
        case .failed:
            DSMessage(TodayStrings.loadFailed) {
                DSButton(TodayStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let rollup):
            DSSectionHeader(TodayStrings.needsYou)
            DSRowList {
                ForEach(rollup.items) { item in
                    DSRowButton { viewModel.select(itemID: item.id) } content: {
                        DSAttentionRow(
                            badge: item.level.title, badgeTone: item.level.badgeTone, title: item.title,
                            detail: item.detailLine, owner: item.acknowledgedText, age: item.waitingText,
                            isSelected: item.id == viewModel.selectedItem?.id
                        )
                    }
                }
            }
            teams(rollup)
        }
    }

    private func teams(_ rollup: TodayRollup) -> some View {
        DSTable(
            TodayStrings.sectionTeams,
            meta: String(localized: TodayStrings.metaNotRanked),
            columns: [
                TodayStrings.columnTeam, TodayStrings.columnDelivery, TodayStrings.columnServiceSla,
                TodayStrings.columnSecurityOverdue, TodayStrings.columnSpendForecast, TodayStrings.columnPeople,
            ]
        ) {
            ForEach(rollup.teams) { team in
                DSTableRow {
                    DSTableText(team.team, isFirstColumn: true)
                    cell(team.delivery.text, tone: team.delivery.tone)
                    cell(team.serviceSla.formatted(.percent.precision(.fractionLength(0))), tone: team.slaTone)
                    cell(team.securityOverdue.formatted(), tone: team.securityTone)
                    cell(team.spend.text, tone: team.spend.tone)
                    DSTableText(team.peopleText, secondary: true)
                }
            }
        }
    }

    @ViewBuilder
    private func cell(_ text: String, tone: Tone) -> some View {
        if tone == .neutral {
            DSTableText(text, secondary: true)
        } else {
            DSTableStatus(text, tone: tone.designTone)
        }
    }
}

/// The panel for one item: who and how long, the conversation, and, for an
/// escalation, Acknowledge and a reply box.
struct HeadItemPanel<ViewModel: TodayRollupViewModel>: View {
    let viewModel: ViewModel
    let item: HeadItem
    let onAddAction: () -> Void

    var body: some View {
        DSDetailPanel {
            DSInspectorHeader(
                eyebrow: String(localized: item.level.title), eyebrowTone: item.level.tone, title: item.title
            ) {
                viewModel.select(itemID: nil)
            }
            DSFactList(item.facts)
            if !item.thread.isEmpty {
                DSThread(TodayStrings.headThread, messages: item.thread.map { $0.designMessage(viewer: .headOfEngineering) })
            }
            if item.canRespond { actions }
        }
    }

    @ViewBuilder
    private var actions: some View {
        if item.isAcknowledged {
            DSStatusText(String(localized: TodayStrings.headAcknowledged), tone: .good)
        }
        DSNoteField(
            TodayStrings.headReplyTitle,
            prompt: TodayStrings.headReplyPrompt,
            text: Binding(get: { viewModel.draft }, set: { viewModel.updateDraft($0) })
        )
        if let failure = viewModel.actionFailure {
            DSStatusText(failure.text, tone: .bad)
        }
        DSButtonRow {
            DSButton(TodayStrings.headSendReply, isLoading: viewModel.isReplying) {
                Task { await viewModel.reply() }
            }
            if !item.isAcknowledged {
                DSButton(TodayStrings.headAcknowledge, kind: .secondary, isLoading: viewModel.isAcknowledging) {
                    Task { await viewModel.acknowledge() }
                }
            }
            DSButton(TodayStrings.addAction, kind: .secondary, action: onAddAction)
        }
    }
}
