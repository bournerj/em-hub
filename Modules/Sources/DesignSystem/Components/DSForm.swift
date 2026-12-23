import SwiftUI

/// A small form in a sheet: a title, the fields, and Cancel and a main button at
/// the bottom. Esc cancels and Return saves, as in every Mac sheet.
public struct DSFormSheet<Fields: View>: View {
    private let title: LocalizedStringResource
    private let cancelTitle: LocalizedStringResource
    private let saveTitle: LocalizedStringResource
    private let failure: LocalizedStringResource?
    private let isSaving: Bool
    private let onCancel: () -> Void
    private let onSave: () -> Void
    private let fields: Fields

    /// - Parameters:
    ///   - failure: Why saving didn't work, shown above the buttons.
    ///   - isSaving: Shows a spinner in the main button, and turns everything off until it is done.
    public init(
        _ title: LocalizedStringResource, cancel cancelTitle: LocalizedStringResource, save saveTitle: LocalizedStringResource,
        failure: LocalizedStringResource? = nil, isSaving: Bool = false,
        onCancel: @escaping () -> Void, onSave: @escaping () -> Void, @ViewBuilder fields: () -> Fields
    ) {
        self.title = title
        self.cancelTitle = cancelTitle
        self.saveTitle = saveTitle
        self.failure = failure
        self.isSaving = isSaving
        self.onCancel = onCancel
        self.onSave = onSave
        self.fields = fields()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x16) {
            Text(title)
                .dsTextStyle(.title3)
                .accessibilityAddTraits(.isHeader)
            fields.disabled(isSaving)
            if let failure { DSStatusText(String(localized: failure), tone: .bad) }
            HStack(spacing: DSSpacing.x8) {
                Spacer()
                DSButton(cancelTitle, kind: .secondary, action: onCancel)
                    .keyboardShortcut(.cancelAction)
                    .disabled(isSaving)
                DSButton(saveTitle, isLoading: isSaving, action: onSave)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(DSSpacing.x20)
        .frame(width: DSSize.formSheetWidth)
        .background(DSColor.surface)
    }
}

/// A form field: its label above it and, when something is wrong, what to do about it below.
private struct DSFormField<Control: View>: View {
    let label: LocalizedStringResource
    let error: LocalizedStringResource?
    @ViewBuilder let control: Control

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x4) {
            Text(label).dsTextStyle(.bodyStrong).accessibilityHidden(true)
            control
                .accessibilityHint(error.map { String(localized: $0) } ?? "")
            if let error { DSStatusText(String(localized: error), tone: .bad) }
        }
    }
}

/// A red line around a control that needs putting right.
private struct DSErrorOutline: ViewModifier {
    let hasError: Bool

    func body(content: Content) -> some View {
        content.overlay {
            if hasError {
                RoundedRectangle(cornerRadius: DSRadius.medium).strokeBorder(DSColor.red, lineWidth: DSSize.rule)
            }
        }
    }
}

/// A labelled line of text in a form.
public struct DSFormTextField: View {
    private let label: LocalizedStringResource
    private let prompt: LocalizedStringResource
    private let error: LocalizedStringResource?
    private let text: Binding<String>
    private let isFocused: FocusState<Bool>.Binding

    /// - Parameters:
    ///   - prompt: The hint inside the field while it is empty.
    ///   - error: What is wrong and how to fix it.
    public init(
        _ label: LocalizedStringResource, prompt: LocalizedStringResource, text: Binding<String>,
        error: LocalizedStringResource? = nil, isFocused: FocusState<Bool>.Binding
    ) {
        self.label = label
        self.prompt = prompt
        self.text = text
        self.error = error
        self.isFocused = isFocused
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: DSRadius.medium)
        DSFormField(label: label, error: error) {
            TextField(text: text, prompt: Text(prompt).foregroundStyle(DSColor.slate)) { Text(label) }
                .textFieldStyle(.plain)
                .dsTextStyle(.body)
                .focused(isFocused)
                .accessibilityLabel(Text(label))
                .padding(.horizontal, DSSpacing.x12)
                .frame(minHeight: DSSize.control)
                .background(DSColor.surface, in: shape)
                .overlay { shape.strokeBorder(DSColor.controlBorder, lineWidth: DSSize.hairline) }
                .modifier(DSErrorOutline(hasError: error != nil))
        }
    }
}

/// A labelled menu in a form. Nothing is chosen until the person chooses.
public struct DSFormMenu<Value: Hashable>: View {
    private let label: LocalizedStringResource
    private let prompt: LocalizedStringResource
    private let error: LocalizedStringResource?
    private let selection: Binding<Value?>
    private let options: [(value: Value, title: String)]

    /// - Parameter prompt: Shown while nothing is chosen, such as "Choose an area".
    public init(
        _ label: LocalizedStringResource, prompt: LocalizedStringResource, selection: Binding<Value?>,
        options: [(value: Value, title: String)], error: LocalizedStringResource? = nil
    ) {
        self.label = label
        self.prompt = prompt
        self.selection = selection
        self.options = options
        self.error = error
    }

    public var body: some View {
        DSFormField(label: label, error: error) {
            Picker(selection: selection) {
                if selection.wrappedValue == nil { Text(prompt).tag(Value?.none) }
                ForEach(options.indices, id: \.self) { index in
                    Text(options[index].title).tag(Value?.some(options[index].value))
                }
            } label: {
                Text(label)
            }
            .pickerStyle(.menu)
            .buttonSizing(.flexible)
            .labelsHidden()
            .modifier(DSErrorOutline(hasError: error != nil))
        }
    }
}

/// A labelled day in a form, with the system's calendar.
public struct DSFormDate: View {
    private let label: LocalizedStringResource
    private let selection: Binding<Date>
    private let earliest: Date

    /// - Parameter earliest: The first day that can be chosen.
    public init(_ label: LocalizedStringResource, selection: Binding<Date>, earliest: Date) {
        self.label = label
        self.selection = selection
        self.earliest = earliest
    }

    public var body: some View {
        DSFormField(label: label, error: nil) {
            DatePicker(selection: selection, in: earliest..., displayedComponents: .date) { Text(label) }
                .datePickerStyle(.compact)
                .labelsHidden()
        }
    }
}

/// Buttons side by side, or stacked when the panel is too narrow for them.
public struct DSButtonRow<Buttons: View>: View {
    private let buttons: Buttons

    public init(@ViewBuilder buttons: () -> Buttons) {
        self.buttons = buttons()
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: DSSpacing.x8) { buttons }
            VStack(alignment: .leading, spacing: DSSpacing.x8) { buttons }
        }
    }
}

extension View {
    /// A plus button at the end of the window's toolbar.
    /// - Parameter label: What it adds. Spoken by VoiceOver, and shown when the pointer rests on it.
    public func dsAddButton(_ label: LocalizedStringResource, action: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: action) { Label { Text(label) } icon: { Image(systemName: "plus") } }
                    .help(Text(label))
            }
        }
    }
}
