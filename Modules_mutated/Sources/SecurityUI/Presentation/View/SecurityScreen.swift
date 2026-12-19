import DesignSystem
import SecurityComponent
import SwiftUI

struct SecurityScreen<ViewModel: SecurityViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(SecurityStrings.title))
            .navigationSubtitle(Text(SecurityStrings.subtitle))
            .dsInspector(hasSelection: viewModel.selectedVulnerability != nil, onDismiss: { viewModel.select(vulnerabilityID: nil) }) {
                if let vulnerability = viewModel.selectedVulnerability {
                    VulnerabilityPanel(vulnerability: vulnerability) { viewModel.select(vulnerabilityID: nil) }
                }
            }
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            DSStatStrip {
                ForEach(SecurityMetricKind.allCases, id: \.self) { DSStat(loadingLabel: $0.title) }
            }
            DSLoadingBlock(SecurityStrings.loadingScreen)
        case .failed:
            DSMessage(SecurityStrings.loadFailed) {
                DSButton(SecurityStrings.tryAgain, kind: .secondary) { Task { await viewModel.reload() } }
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
            vulnerabilities(overview)
            HStack(alignment: .top, spacing: DSSpacing.x32) {
                expiring(overview)
                tasks(overview)
            }
        }
    }

    private func vulnerabilities(_ overview: SecurityOverview) -> some View {
        DSTable(
            SecurityStrings.sectionVulnerabilities,
            meta: String(localized: SecurityStrings.metaOldestFirst),
            columns: [
                SecurityStrings.columnFinding, SecurityStrings.columnRepository, SecurityStrings.columnSeverity,
                SecurityStrings.columnAge, SecurityStrings.columnFixDue,
            ]
        ) {
            ForEach(overview.vulnerabilities) { vulnerability in
                DSTableRow {
                    DSTableLink(vulnerability.title, isSelected: vulnerability.id == viewModel.selectedVulnerabilityID) {
                        viewModel.select(vulnerabilityID: vulnerability.id)
                    }
                    DSTableText(vulnerability.repository, secondary: true)
                    DSTableText(vulnerability.severity.text, secondary: true)
                    DSTableText(vulnerability.ageText, secondary: true)
                    DSTableStatus(vulnerability.fixDueText, tone: vulnerability.fixTone.designTone)
                }
            }
        }
    }

    private func expiring(_ overview: SecurityOverview) -> some View {
        DSTable(
            SecurityStrings.sectionExpiring,
            meta: String(localized: SecurityStrings.metaExpiring),
            columns: [SecurityStrings.columnItem, SecurityStrings.columnOwner, SecurityStrings.columnExpires]
        ) {
            ForEach(overview.expiring) { item in
                DSTableRow {
                    DSTableText(item.name, isFirstColumn: true)
                    DSTableText(item.owner, secondary: true)
                    DSTableStatus(item.expiresText, tone: item.tone.designTone)
                }
            }
        }
    }

    private func tasks(_ overview: SecurityOverview) -> some View {
        DSTable(
            SecurityStrings.sectionTasks,
            meta: String(localized: SecurityStrings.metaNext3Months),
            columns: [SecurityStrings.columnTask, SecurityStrings.columnDue]
        ) {
            ForEach(overview.tasks) { task in
                DSTableRow {
                    DSTableText(task.title, isFirstColumn: true)
                    if task.tone == .neutral {
                        DSTableText(task.dueText, secondary: true)
                    } else {
                        DSTableStatus(task.dueText, tone: task.tone.designTone)
                    }
                }
            }
        }
    }
}

/// The side panel for one vulnerability.
struct VulnerabilityPanel: View {
    let vulnerability: Vulnerability
    let onClose: () -> Void

    var body: some View {
        DSDetailPanel {
            DSInspectorHeader(
                eyebrow: vulnerability.eyebrow,
                eyebrowTone: vulnerability.fixTone.designTone,
                title: vulnerability.title,
                onClose: onClose
            )
            Text(vulnerability.summary).dsTextStyle(.body)
            DSFactList(vulnerability.facts)
            ForEach(vulnerability.progress, id: \.self) { line in
                Text(line).dsTextStyle(.callout, .secondary)
            }
        }
    }
}
