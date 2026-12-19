import DesignSystem
import GoalsComponent
import SwiftUI

struct GoalsScreen<ViewModel: GoalsViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(GoalsStrings.title))
            .navigationSubtitle(Text(subtitle))
            .task { await viewModel.load() }
    }

    private var subtitle: String {
        guard case .loaded(let overview) = viewModel.state else { return "" }
        switch overview.audience {
        case .engineeringManager: return String(localized: GoalsStrings.subtitlePeriod(overview.period.text))
        case .headOfEngineering: return String(localized: GoalsStrings.subtitleLadder)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSLoadingBlock(GoalsStrings.loadingScreen)
        case .failed:
            DSMessage(GoalsStrings.loadFailed) {
                DSButton(GoalsStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let overview):
            if overview.companyObjectives.isEmpty {
                DSMessage(GoalsStrings.noGoals) { EmptyView() }
            } else if overview.audience == .headOfEngineering {
                ForEach(overview.companyObjectives) { company in ladder(company) }
            } else {
                ForEach(overview.companyObjectives) { company in
                    ForEach(company.teamObjectives) { objective in
                        DSObjective(
                            title: objective.title,
                            feeds: String(localized: GoalsStrings.feeds(company.title)),
                            fraction: Double(objective.progress) / 100,
                            statusText: objective.statusLine,
                            tone: objective.status.tone.designTone,
                            keyResults: objective.keyResultFacts
                        )
                    }
                }
            }
        }
    }

    private func ladder(_ company: CompanyObjective) -> some View {
        DSTable(
            heading: company.title,
            meta: String(localized: GoalsStrings.overall(company.overallProgress.percentText)),
            columns: [
                GoalsStrings.columnTeamObjective, GoalsStrings.columnTeam, GoalsStrings.columnProgress,
                GoalsStrings.columnStatus,
            ]
        ) {
            ForEach(company.teamObjectives) { objective in
                DSTableRow {
                    DSTableText(objective.title, isFirstColumn: true)
                    DSTableText(objective.team, secondary: true)
                    DSTableText(objective.progress.percentText, secondary: true)
                    DSTableStatus(objective.status.text, tone: objective.status.tone.designTone)
                }
            }
        }
    }
}
