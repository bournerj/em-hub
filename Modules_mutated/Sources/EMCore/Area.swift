/// The places in the app, in sidebar order. Shared by every feature, so it
/// lives in this small library rather than in any one component.
public enum Area: String, CaseIterable, Identifiable, Sendable {
    case today, myActions
    case engineering, delivery, service, security, finance, people
    case goals, risks

    public var id: String { rawValue }

    /// The six areas shown as health figures on Today.
    public static let healthAreas: [Area] = [.engineering, .delivery, .service, .security, .finance, .people]
}

/// Whether a figure is good, needs attention, or is urgent.
public enum Tone: Sendable {
    case neutral, good, warn, bad
}
