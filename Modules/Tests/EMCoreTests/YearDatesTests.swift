import EMCore
import Foundation
import Testing

struct YearDatesTests {
    private let calendar = Calendar(identifier: .gregorian)

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    @Test func nextIsLaterThisYearOrElseNextYear() {
        #expect(calendar.next(month: 12, day: 25, from: date(2026, 12, 17, hour: 15)) == date(2026, 12, 25))
        #expect(calendar.next(month: 1, day: 6, from: date(2026, 12, 17, hour: 15)) == date(2027, 1, 6))
    }

    @Test func previousIsEarlierThisYearOrElseLastYear() {
        #expect(calendar.previous(month: 10, day: 14, from: date(2026, 12, 17, hour: 15)) == date(2026, 10, 14))
        #expect(calendar.previous(month: 12, day: 25, from: date(2026, 12, 17, hour: 15)) == date(2025, 12, 25))
    }

    @Test func todayCountsForBothHoweverLateItIs() {
        let evening = date(2026, 12, 17, hour: 23)
        #expect(calendar.next(month: 12, day: 17, from: evening) == date(2026, 12, 17))
        #expect(calendar.previous(month: 12, day: 17, from: evening) == date(2026, 12, 17))
    }

    @Test func aLeapDayFallsOnTheFirstOfMarchInOtherYears() {
        #expect(calendar.next(month: 2, day: 29, from: date(2028, 1, 1)) == date(2028, 2, 29))
        #expect(calendar.next(month: 2, day: 29, from: date(2027, 1, 1)) == date(2027, 3, 1))
    }
}

struct AreaTests {
    @Test func todayShowsTheHealthOfSixAreasInSidebarOrder() {
        #expect(Area.healthAreas == Area.allCases.filter { ![.today, .myActions, .goals, .risks].contains($0) })
        #expect(Set(Area.allCases.map(\.id)).count == Area.allCases.count)
    }
}
