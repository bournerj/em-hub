import SwiftUI

/// A row of choices where exactly one is selected, such as a risk's level.
/// Changing it calls `onChange`; the caller saves and then updates `selection`.
/// While `isWorking` the choices ignore clicks.
public struct DSSegmentedControl<Value: Hashable>: View {
    private let label: LocalizedStringResource
    private let selection: Value
    private let options: [(value: Value, title: LocalizedStringResource)]
    private let isWorking: Bool
    private let onChange: (Value) -> Void

    /// - Parameter label: What the choices are for, spoken by VoiceOver, such as "Level".
    public init(
        _ label: LocalizedStringResource, selection: Value, options: [(value: Value, title: LocalizedStringResource)],
        isWorking: Bool = false, onChange: @escaping (Value) -> Void
    ) {
        self.label = label
        self.selection = selection
        self.options = options
        self.isWorking = isWorking
        self.onChange = onChange
    }

    public var body: some View {
        HStack(spacing: DSSpacing.x8) {
            Picker(selection: Binding(get: { selection }, set: onChange)) {
                ForEach(options.indices, id: \.self) { index in
                    Text(options[index].title).tag(options[index].value)
                }
            } label: {
                Text(label)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .disabled(isWorking)
            .accessibilityLabel(Text(label))
            if isWorking { ProgressView().controlSize(.small) }
        }
    }
}

/// A single line of text to type into. The label is its hint. `onSubmit` runs when the person presses
/// Return. While `isWorking` it ignores typing and shows a spinner.
public struct DSTextField: View {
    private let label: LocalizedStringResource
    private let text: Binding<String>
    private let isWorking: Bool
    private let onSubmit: () -> Void

    /// - Parameter label: Shown as the hint inside the field, and spoken by VoiceOver.
    public init(_ label: LocalizedStringResource, text: Binding<String>, isWorking: Bool = false, onSubmit: @escaping () -> Void) {
        self.label = label
        self.text = text
        self.isWorking = isWorking
        self.onSubmit = onSubmit
    }

    public var body: some View {
        HStack(spacing: DSSpacing.x8) {
            TextField(text: text) { Text(label) }
                .textFieldStyle(.plain)
                .dsTextStyle(.body)
                .disabled(isWorking)
                .onSubmit(onSubmit)
                .accessibilityLabel(Text(label))
            if isWorking { ProgressView().controlSize(.small) }
        }
        .padding(.horizontal, DSSpacing.x12)
        .frame(minHeight: DSSize.control)
        .background(DSColor.surface, in: RoundedRectangle(cornerRadius: DSRadius.medium))
        .overlay { RoundedRectangle(cornerRadius: DSRadius.medium).strokeBorder(DSColor.controlBorder, lineWidth: DSSize.hairline) }
    }
}
