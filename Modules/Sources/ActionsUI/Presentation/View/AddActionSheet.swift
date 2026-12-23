import ActionsComponent
import DesignSystem
import SwiftUI

/// The form for a new action. It is the same wherever it is opened from.
struct AddActionSheet<ViewModel: AddActionViewModel>: View {
    @Bindable var viewModel: ViewModel
    /// Called with the action's title once it is saved.
    let onAdded: (String) -> Void
    let onCancel: () -> Void
    @FocusState private var isTitleFocused: Bool
    @AccessibilityFocusState private var isAreaFocused: Bool

    var body: some View {
        DSFormSheet(
            ActionsStrings.add, cancel: ActionsStrings.addCancel, save: ActionsStrings.add,
            failure: viewModel.saveFailed ? ActionsStrings.addFailed : nil, isSaving: viewModel.isSaving,
            onCancel: onCancel, onSave: { Task { await save() } }
        ) {
            DSFormTextField(
                ActionsStrings.addTitleField, prompt: ActionsStrings.addTitlePrompt, text: $viewModel.title,
                error: viewModel.isTitleMissing ? ActionsStrings.addTitleMissing : nil, isFocused: $isTitleFocused
            )
            DSFormMenu(
                ActionsStrings.addAreaField, prompt: ActionsStrings.addAreaPrompt, selection: $viewModel.source,
                options: viewModel.sources.map { ($0, $0.text) },
                error: viewModel.isSourceMissing ? ActionsStrings.addAreaMissing : nil
            )
            .accessibilityFocused($isAreaFocused)
            DSFormDate(ActionsStrings.addDueField, selection: $viewModel.due, earliest: viewModel.earliestDue)
        }
        .defaultFocus($isTitleFocused, true)
        .interactiveDismissDisabled(viewModel.isSaving)
        .dsAnnouncing(viewModel.announcement)
    }

    private func save() async {
        if let title = await viewModel.save() {
            onAdded(title)
        } else if viewModel.isTitleMissing {
            isTitleFocused = true
        } else if viewModel.isSourceMissing {
            isAreaFocused = true
        }
    }
}

/// Shows the form over a screen while there is a request for it, and has
/// VoiceOver say what was added once it closes.
public struct AddActionPresenter: ViewModifier {
    @Binding var request: AddActionRequest?
    let addAction: any AddAction
    let onAdded: () async -> Void
    @State private var announcement: DSAnnouncement?

    public func body(content: Content) -> some View {
        content
            .sheet(item: $request) { request in
                AddActionRoot(request: request, addAction: addAction) { title in
                    self.request = nil
                    announcement = DSAnnouncement(
                        id: (announcement?.id ?? 0) + 1, text: String(localized: ActionsStrings.added(title))
                    )
                    Task { await onAdded() }
                } onCancel: {
                    self.request = nil
                }
            }
            .dsAnnouncing(announcement)
    }
}

/// Keeps the view model alive while the app re-draws around the sheet.
private struct AddActionRoot: View {
    @State private var viewModel: RealAddActionViewModel
    private let onAdded: (String) -> Void
    private let onCancel: () -> Void

    init(request: AddActionRequest, addAction: any AddAction, onAdded: @escaping (String) -> Void, onCancel: @escaping () -> Void) {
        _viewModel = State(initialValue: RealAddActionViewModel(request: request, addAction: addAction))
        self.onAdded = onAdded
        self.onCancel = onCancel
    }

    var body: some View {
        AddActionSheet(viewModel: viewModel, onAdded: onAdded, onCancel: onCancel)
    }
}
