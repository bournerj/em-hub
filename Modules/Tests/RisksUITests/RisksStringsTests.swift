import Foundation
import RisksComponent
import Testing

@testable import RisksUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct RisksStringsTests {
    private func risk(sharing: RiskSharing, teams: [String] = ["Payments"], acknowledged: Date? = nil) -> Risk {
        Risk(
            id: "r", title: "t", summary: "s", level: .high, owner: "Sam O.", teams: teams, sharing: sharing,
            raised: .now, review: .now, reviewIn: .zero, service: "ledger-service", mitigation: ["Write the runbook"],
            acknowledged: acknowledged
        )
    }

    @Test func eyebrowNamesTheLevelAndHowItIsShared() {
        #expect(risk(sharing: .escalated).eyebrow == "High risk · Escalated")
        #expect(risk(sharing: .shared).eyebrow == "High risk · Shared")
        #expect(risk(sharing: .teamOnly).eyebrow == "High risk")
    }

    @Test func sharingReadsLikeTheDesign() {
        #expect(RiskSharing.escalated.text == "Escalated")
        #expect(RiskSharing.teamOnly.text == "No")
    }

    @Test func factsIncludeTheServiceOnlyWhenThereIsOne() {
        #expect(risk(sharing: .teamOnly).facts.count == 4)
        #expect(risk(sharing: .teamOnly).facts.last?.value == "ledger-service")
    }

    @Test func mitigationEndsWithTheAcknowledgement() {
        let lines = risk(sharing: .escalated, acknowledged: .now).mitigationLines
        #expect(lines.count == 2)
        #expect(lines[0] == "Write the runbook")
        #expect(lines[1].hasPrefix("Head of Engineering acknowledged"))
        #expect(risk(sharing: .teamOnly).mitigationLines == ["Write the runbook"])
    }

    @Test func teamsAreListedInWords() {
        #expect(risk(sharing: .shared, teams: ["Payments", "Mobile"]).teamsText == "Payments and Mobile")
        let everyone = Decision(id: "d", title: "t", reason: "r", decided: .now, teams: [], isShared: true)
        #expect(everyone.teamsText == "All")
    }

    @Test func levelsAreNamed() {
        #expect(RiskLevel.high.text == "High")
        #expect(RiskLevel.low.text == "Low")
    }

    @Test func editFailuresNameTheRisk() {
        #expect(String(localized: RiskEditFailure.level(title: "T").text) == "Couldn't change the level of: T")
        #expect(String(localized: RiskEditFailure.step(title: "T").text) == "Couldn't add the step to: T")
        #expect(String(localized: RiskEditFailure.acknowledge(title: "T").text) == "Couldn't acknowledge: T")
    }
}
