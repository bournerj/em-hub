import EMCore
import Foundation
import SecurityComponent
import Testing

@testable import SecurityUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct SecurityStringsTests {
    private func vulnerability(severity: VulnerabilitySeverity = .high, fixDueIn days: Int) -> Vulnerability {
        Vulnerability(
            id: "v", title: "t", summary: "s", repository: "payments-api", severity: severity, found: .now, fixDue: .now,
            age: .seconds(34 * 86400), fixDueIn: .seconds(days * 86400), fixPlan: .nextMinorVersion, owner: "Tom B.", progress: []
        )
    }

    @Test func notesAreWorded() {
        #expect(SecurityNote.noneOpen.text == "None open")
        #expect(SecurityNote.pastFixDate(1).text == "1 past its fix date")
        #expect(SecurityNote.pastFixDate(2).text == "2 past their fix date")
        #expect(SecurityNote.nextIn(.seconds(3 * 86400)).text == "Next in 3 days")
        #expect(SecurityNote.framework("PCI DSS").text == "PCI DSS")
    }

    @Test func fixDatesReadLikeTheDesign() {
        #expect(vulnerability(fixDueIn: -4).fixDueText == "4 days late")
        #expect(vulnerability(fixDueIn: 2).fixDueText == "In 2 days")
        #expect(vulnerability(fixDueIn: -4).eyebrow == "High · 4 days late")
        #expect(vulnerability(fixDueIn: 2).ageText == "34 days")
    }

    @Test func factsListEveryLineOfTheDesign() {
        let facts = vulnerability(fixDueIn: 2).facts
        #expect(facts.map(\.value).suffix(2) == ["Next minor version", "Tom B."])
        #expect(facts.count == 5)
    }

    @Test func everyMetricHasATitle() {
        for kind in SecurityMetricKind.allCases {
            #expect(!String(localized: kind.title).contains("metric."))
        }
    }

    @Test func severitiesAreNamed() {
        #expect(VulnerabilitySeverity.critical.text == "Critical")
        #expect(VulnerabilitySeverity.medium.text == "Medium")
    }
}
