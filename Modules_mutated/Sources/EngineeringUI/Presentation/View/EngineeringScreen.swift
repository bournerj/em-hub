import DesignSystem
import EngineeringComponent
import SwiftUI

struct EngineeringScreen<ViewModel: EngineeringViewModel>: View {
    let viewModel: ViewModel
    let openRepository: (RepositoryRoute) -> Void

    var body: some View {
        DSScreen {
            DSSectionHeader(EngineeringStrings.sectionPerformance)
            content
        }
        .navigationTitle(Text(EngineeringStrings.title))
        .navigationSubtitle(Text(EngineeringStrings.subtitle))
        .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(MetricKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(EngineeringStrings.loadingScreen)
        case .failed:
            DSMessage(EngineeringStrings.loadFailed) {
                DSButton(EngineeringStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
            }
        case .loaded(let overview):
            DSStatStrip {
                ForEach(overview.metrics) { metric in
                    DSStat(
                        label: metric.kind.title,
                        value: metric.measure.text(),
                        caption: metric.note.text,
                        tone: metric.tone.designTone
                    )
                }
            }
            HStack(alignment: .top, spacing: DSSpacing.x32) {
                VStack(alignment: .leading, spacing: DSSpacing.x32) {
                    repositories(overview)
                    reviewQueue(overview)
                }
                VStack(alignment: .leading, spacing: DSSpacing.x32) {
                    engineers(overview)
                    tooling(overview)
                }
            }
        }
    }

    private func repositories(_ overview: EngineeringOverview) -> some View {
        DSTable(
            EngineeringStrings.sectionRepositories,
            meta: String(localized: EngineeringStrings.metaJoined(
                String(localized: EngineeringStrings.repositoryCount(overview.repositoryCount)),
                String(localized: EngineeringStrings.repositoriesShown(overview.repositories.count))
            )),
            columns: [
                EngineeringStrings.columnRepository, EngineeringStrings.columnOpenPullRequests,
                EngineeringStrings.columnMainBuild, EngineeringStrings.columnFlakyTests,
            ]
        ) {
            ForEach(overview.repositories) { repository in
                DSTableRow {
                    DSTableLink(repository.name) {
                        openRepository(RepositoryRoute(id: repository.id, name: repository.name))
                    }
                    DSTableText(repository.openPullRequests.formatted())
                    DSTableStatus(repository.mainBuild.text, tone: repository.mainBuild.tone)
                    DSTableStatus(repository.flakyTests.formatted(), tone: repository.flakyTone.designTone)
                }
            }
        }
    }

    private func reviewQueue(_ overview: EngineeringOverview) -> some View {
        DSTable(
            EngineeringStrings.sectionReview,
            meta: String(localized: EngineeringStrings.metaOldestFirst),
            columns: [EngineeringStrings.columnPullRequest, EngineeringStrings.columnAuthor, EngineeringStrings.columnWaiting]
        ) {
            ForEach(overview.reviewQueue) { request in
                DSTableRow {
                    DSTableText(
                        String(localized: EngineeringStrings.pullRequestInRepository(request.repository, request.title)),
                        isFirstColumn: true
                    )
                    DSTableText(request.author, secondary: true)
                    DSTableStatus(request.waiting.waitText, tone: request.waitingTone)
                }
            }
        }
    }

    private func engineers(_ overview: EngineeringOverview) -> some View {
        DSTable(
            EngineeringStrings.sectionEngineers,
            columns: [EngineeringStrings.columnName, EngineeringStrings.columnGithub, EngineeringStrings.columnFocus]
        ) {
            ForEach(overview.engineers) { engineer in
                DSTableRow {
                    DSTableText(engineer.name, isFirstColumn: true)
                    DSTableText(String(localized: EngineeringStrings.githubHandle(engineer.githubHandle)), secondary: true)
                    DSTableText(engineer.focus, secondary: true)
                }
            }
        }
    }

    private func tooling(_ overview: EngineeringOverview) -> some View {
        DSTable(
            EngineeringStrings.sectionTooling,
            meta: String(localized: EngineeringStrings.metaNext90Days),
            columns: [EngineeringStrings.columnItem, EngineeringStrings.columnStatus]
        ) {
            ForEach(overview.tooling) { item in
                DSTableRow {
                    DSTableText(item.subject.text, isFirstColumn: true)
                    DSTableStatus(item.status.text, tone: item.status.tone.designTone)
                }
            }
        }
    }
}

/// Which repository to show.
struct RepositoryRoute: Hashable {
    let id: String
    let name: String
}
