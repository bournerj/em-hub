import Foundation

/// A number with its unit, kept as a value so the UI formats it for the user's
/// language and region.
public enum Measure: Hashable, Sendable {
    case perWeek(Double)
    case perDay(Double)
    case days(Double)
    case minutes(Int)
    /// 0.09 is 9%.
    case percent(Double)
    case score(Int)
}
