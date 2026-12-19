/// The icons in the sidebar. These are SF Symbols, so macOS draws them.
public enum DSIcon {
    case today, myActions, engineering, delivery, service, security, finance, people, goals, risks

    var systemName: String {
        switch self {
        case .today: "sun.max"
        case .myActions: "checklist"
        case .engineering: "chevron.left.forwardslash.chevron.right"
        case .delivery: "rectangle.3.group"
        case .service: "waveform.path.ecg"
        case .security: "shield"
        case .finance: "sterlingsign.circle"
        case .people: "person.2"
        case .goals: "target"
        case .risks: "exclamationmark.triangle"
        }
    }
}
