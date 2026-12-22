import EMCore
import EngineeringComponent
import Foundation
import Testing

@testable import EngineeringUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct EngineeringStringsTests {
    @Test func measuresReadLikeTheDesign() {
        #expect(Measure.perWeek(3.4).text() == "3.4 / wk")
        #expect(Measure.days(1.8).text() == "1.8 days")
        #expect(Measure.minutes(42).text() == "42 min")
        #expect(Measure.percent(0.09).text() == "9%")
        #expect(Measure.score(71).text() == "71")
    }

    @Test func notesLeaveTheUnitOffRates() {
        #expect(MetricNote.raisedFrom(.perWeek(3.1)).text == "Up from 3.1")
        #expect(MetricNote.loweredFrom(.days(2.3)).text == "Down from 2.3 days")
        #expect(MetricNote.raisedSince(points: 3, quarter: 3).text == "Up 3 since Q3")
        #expect(MetricNote.target(.percent(0.6)).text == "Target 60%")
    }

    @Test func countsUseTheRightPluralForm() {
        #expect(String(localized: EngineeringStrings.repositoryCount(1)) == "1 repo")
        #expect(String(localized: EngineeringStrings.repositoryCount(14)) == "14 repos")
    }

    @Test func waitsAreShownInTheLargestUnit() {
        #expect(Duration.days(3).waitText == "3 days")
        #expect(Duration.hours(4).waitText == "4 hours")
    }

    @Test func everyMetricHasATitle() {
        for kind in MetricKind.allCases {
            #expect(String(localized: kind.title).contains(" · "))
        }
    }

    @Test func tableWordsComeFromTheCatalog() {
        #expect(String(localized: EngineeringStrings.columnOpenPullRequests) == "Open PRs")
        #expect(String(localized: EngineeringStrings.toolingRuntime("Node 22", "checkout-web")) == "Node 22 on checkout-web")
    }
}

private extension Duration {
    static func hours(_ n: Int) -> Duration { .seconds(n * 3600) }
    static func days(_ n: Int) -> Duration { .seconds(n * 86400) }
}

struct RateTests {
    /// A figure has its unit; inside a note such as "Up from 3.1" it doesn't.
    @Test func ratesOnlyShowTheirUnitOutsideANote() {
        #expect(Measure.perDay(4.2).text() == String(localized: EngineeringStrings.unitPerDay("4.2")))
        #expect(Measure.perDay(4.2).noteText == "4.2")
        #expect(Measure.perWeek(3.1).text() == String(localized: EngineeringStrings.unitPerWeek("3.1")))
        #expect(Measure.perWeek(3.1).noteText == "3.1")
    }
}
