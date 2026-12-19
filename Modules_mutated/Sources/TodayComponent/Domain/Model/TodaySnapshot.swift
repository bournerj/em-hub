// swiftformat:disable all
// swiftlint:disable all

import EMCore
import Foundation

/// The headline number of a stat, as a value the UI formats.
public enum Figure: Hashable, Sendable {
    case days(Double)
    /// 0.68 is 68%.
    case percent(Double)
    case count(Int)
    case money(Decimal, currencyCode: String)
    case ratio(Int, of: Int)
}

/// The line under a stat. The UI words each case in the user's language.
public enum StatNote: Hashable, Sendable {
    case leadTimeImproving
    case sprintDay(Int, of: Int)
    case slasDueToday
    case certificateExpires(inDays: Int)
    case yesterdayChange(percent: Int)
    case peopleInToday
}

/// One headline figure for an area.
public struct HealthStat: Identifiable, Hashable, Sendable {
    public let area: Area
    public let figure: Figure
    public let note: StatNote
    public let tone: Tone
    public var id: Area { area }

    public init(area: Area, figure: Figure, note: StatNote, tone: Tone) {
        self.area = area
        self.figure = figure
        self.note = note
        self.tone = tone
    }
}

/// Everything the Today screen shows.
public struct TodaySnapshot: Hashable, Sendable {
    public let date: Date
    public let stats: [HealthStat]
    public var items: [AttentionItem]

    public init(date: Date, stats: [HealthStat], items: [AttentionItem]) {
        self.date = date
        self.stats = stats
        self.items = items
    }

    public var urgentCount: Int { items.filter(\.isUrgent).count }
}

/// Where Today's data has got to.
public enum TodayState: Hashable, Sendable {
    case loading
    case loaded(TodaySnapshot)
    /// The data could not be fetched.
    case failed
}
