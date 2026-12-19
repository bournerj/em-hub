import DesignSystem
import EngineeringComponent
import SwiftUI

struct RepositoryScreen<ViewModel: RepositoryViewModel>: View {
    let viewModel: ViewModel
    let route: RepositoryRoute

    var body: some View {
        DSScreen { content }
            .navigationTitle(route.name)
            .navigationSubtitle(subtitle)
            .task { await viewModel.load() }
    }

    private var subtitle: String {
        guard case .loaded(let detail) = viewModel.state else { return String() }
        return String(localized: EngineeringStrings.repositoryOwnedBy(detail.ownerTeam))
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSLoadingBlock(EngineeringStrings.loadingRepository)
        case .failed(let failure):
            DSMessage(failure.repositoryText) {
                if failure == .unavailable {
                    DSButton(EngineeringStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
                }
            }
        case .loaded(let detail):
            stats(detail)
            HStack(alignment: .top, spacing: DSSpacing.x32) {
                VStack(alignment: .leading, spacing: DSSpacing.x32) {
                    pullRequests(detail)
                    flakyTests(detail)
                }
                VStack(alignment: .leading, spacing: DSSpacing.x32) {
                    builds(detail)
                    health(detail)
                }
            }
        }
    }

    private func stats(_ detail: RepositoryDetail) -> some View {
        DSStatStrip {
            switch detail.mainBuild {
            case .passing:
                DSStat(label: EngineeringStrings.statMainBuild, value: detail.mainBuild.text, caption: "", tone: .good)
            case .failing(let since):
                DSStat(
                    label: EngineeringStrings.statMainBuild,
                    value: detail.mainBuild.text,
                    caption: String(localized: EngineeringStrings.noteFailingSince(since.formatted(.dateTime.hour().minute()))),
                    tone: .bad
                )
            }
            DSStat(
                label: EngineeringStrings.statOpenPullRequests,
                value: detail.openPullRequests.formatted(),
                caption: detail.pullRequestsOverTarget > 0
                    ? String(localized: EngineeringStrings.noteWaitingOverTarget(detail.pullRequestsOverTarget)) : "",
                tone: .warn
            )
            DSStat(
                label: EngineeringStrings.statFlakyTests,
                value: detail.flakyTestCount.formatted(),
                caption: detail.flakyTestCount > detail.flakyTestsBefore
                    ? String(localized: EngineeringStrings.noteFlakyUpFrom(detail.flakyTestsBefore)) : "",
                tone: .warn
            )
            DSStat(
                label: EngineeringStrings.statDeploys,
                value: Measure.perDay(detail.deploysPerDay).text(),
                caption: String(localized: EngineeringStrings.noteLastDeploy(
                    detail.lastDeploy.formatted(.dateTime.day().month(.abbreviated).hour().minute())
                ))
            )
            DSStat(
                label: EngineeringStrings.statHighVulnerabilities,
                value: detail.highVulnerabilities.formatted(),
                caption: detail.vulnerabilityFixIn.map { String(localized: EngineeringStrings.noteFixDue($0.waitText)) } ?? "",
                tone: .warn
            )
        }
    }

    private func pullRequests(_ detail: RepositoryDetail) -> some View {
        DSTable(
            EngineeringStrings.sectionPullRequests,
            meta: String(localized: EngineeringStrings.pullRequestsShown(detail.pullRequests.count, detail.openPullRequests)),
            columns: [EngineeringStrings.columnTitle, EngineeringStrings.columnAuthor, EngineeringStrings.columnWaiting]
        ) {
            ForEach(detail.pullRequests) { request in
                DSTableRow {
                    DSTableText(request.title, isFirstColumn: true)
                    DSTableText(request.author, secondary: true)
                    DSTableStatus(request.waiting.waitText, tone: request.waitingTone)
                }
            }
        }
    }

    private func flakyTests(_ detail: RepositoryDetail) -> some View {
        DSTable(
            EngineeringStrings.sectionFlakyTests,
            meta: String(localized: EngineeringStrings.metaWorstFirst),
            columns: [EngineeringStrings.columnTest, EngineeringStrings.columnFailed]
        ) {
            ForEach(detail.flakyTests) { test in
                DSTableRow {
                    DSTableText(test.name, isFirstColumn: true)
                    DSTableText(String(localized: EngineeringStrings.failedOfRuns(test.failed, test.runs)), secondary: true)
                }
            }
        }
    }

    private func builds(_ detail: RepositoryDetail) -> some View {
        DSTable(
            EngineeringStrings.sectionBuilds,
            meta: String(localized: EngineeringStrings.metaMainBranch),
            columns: [EngineeringStrings.columnCommit, EngineeringStrings.columnResult, EngineeringStrings.columnTime]
        ) {
            ForEach(detail.recentBuilds) { build in
                DSTableRow {
                    DSTableText(build.commit, isFirstColumn: true)
                    DSTableStatus(
                        String(localized: build.passed ? EngineeringStrings.buildPassed : EngineeringStrings.buildFailed),
                        tone: build.passed ? .good : .bad
                    )
                    DSTableText(build.finishedAt.dayOrTime, secondary: true)
                }
            }
        }
    }

    private func health(_ detail: RepositoryDetail) -> some View {
        DSTable(
            EngineeringStrings.sectionHealth,
            meta: String(localized: EngineeringStrings.metaDependenciesOwnership),
            columns: [EngineeringStrings.columnItem, EngineeringStrings.columnStatus]
        ) {
            ForEach(Array(detail.health.enumerated()), id: \.offset) { _, finding in
                DSTableRow {
                    DSTableText(finding.item, isFirstColumn: true)
                    if finding.tone == .neutral {
                        DSTableText(finding.status, secondary: true)
                    } else {
                        DSTableStatus(finding.status, tone: finding.tone.designTone)
                    }
                }
            }
        }
    }
}
