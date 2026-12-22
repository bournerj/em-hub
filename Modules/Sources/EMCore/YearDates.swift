import Foundation

extension Calendar {
    /// The next time a day of the year comes round, today included. A day that
    /// only some years have, such as 29 February, falls on 1 March in the others.
    public func next(month: Int, day: Int, from now: Date) -> Date {
        let today = startOfDay(for: now)
        let year = component(.year, from: today)
        return [year, year + 1]
            .compactMap { date(from: DateComponents(year: $0, month: month, day: day)) }
            .first { $0 >= today } ?? today
    }

    /// The last time a day of the year came round, today included.
    public func previous(month: Int, day: Int, from now: Date) -> Date {
        let today = startOfDay(for: now)
        let year = component(.year, from: today)
        return [year, year - 1]
            .compactMap { date(from: DateComponents(year: $0, month: month, day: day)) }
            .first { $0 <= today } ?? today
    }
}
