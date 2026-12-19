import EMCore
import Foundation
import ServiceComponent
import Testing

@testable import ServiceUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct ServiceStringsTests {
    @Test func measuresReadLikeTheDesign() {
        #expect(ServiceMeasure.percent(0.94, decimals: 0).text == "94%")
        #expect(ServiceMeasure.percent(0.9996, decimals: 2).text == "99.96%")
        #expect(ServiceMeasure.milliseconds(240).text == "240 ms")
        #expect(ServiceMeasure.minutes(47).text == "47 min")
        #expect(ServiceMeasure.rating(4.6).text == "4.6")
    }

    @Test func notesAreWorded() {
        #expect(ServiceNote.target(.percent(0.95, decimals: 0)).text == "Target 95%")
        #expect(ServiceNote.loweredFrom(.milliseconds(290)).text == "Down from 290 ms")
        #expect(ServiceNote.newReviews(1).text == "1 new review")
        #expect(ServiceNote.newReviews(12).text == "12 new reviews")
    }

    @Test func countsUseTheRightPluralForm() {
        #expect(String(localized: ServiceStrings.pagesOutOfHours(1)) == "1 page out of hours this week")
        #expect(String(localized: ServiceStrings.pagesOutOfHours(3)) == "3 pages out of hours this week")
    }

    @Test func ticketsAndIncidentsAreWorded() {
        let ticket = SupportTicket(
            id: "1", key: "SUP-2291", title: "Refunds failing", summary: "", priority: 2, owner: .unassigned,
            service: "svc", raised: .now, resolveBy: .now, slaLeft: .seconds(3 * 3600), activity: []
        )
        #expect(ticket.line == "SUP-2291 Refunds failing")
        #expect(ticket.priorityText == "P2")
        #expect(ticket.ownerText == "Unassigned")
        #expect(ticket.eyebrow == "P2 ticket · SLA in 3 hours")
        #expect(String(localized: ServiceStrings.severity(2)) == "Sev 2")
    }

    @Test func linkedWorkReadsAsInTheDesign() {
        #expect(LinkedWork.risk("capacity limits are not monitored").text == "Risk: capacity limits are not monitored")
        #expect(LinkedWork.work(key: "PAY-468", title: "Raise pool limit", isDone: true).text == "PAY-468 Raise pool limit, done")
    }

    @Test func everyMetricHasATitle() {
        for kind in ServiceMetricKind.allCases {
            #expect(!String(localized: kind.title).contains("metric."))
        }
    }
}
