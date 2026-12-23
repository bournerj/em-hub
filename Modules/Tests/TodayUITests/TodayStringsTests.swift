import EMCore
import Foundation
import Testing
import TodayComponent

@testable import TodayUI

/// Checks that the catalog and the typed keys agree: a missing or misspelt key
/// would show as the key itself ("today.list.summary") instead of a sentence.
struct TodayStringsTests {
    @Test func plainStringsComeFromTheCatalog() {
        #expect(String(localized: TodayStrings.title) == "Today")
        #expect(String(localized: TodayStrings.escalate) == "Escalate")
        #expect(String(localized: TodayStrings.panelPersonal) == "This is about one person, so it stays with you and can't be escalated.")
    }

    @Test func valuesAreFilledIntoTheSentence() {
        #expect(String(localized: TodayStrings.rowDetail("checkout-web", "Engineering")) == "checkout-web · Engineering")
        #expect(String(localized: TodayStrings.noteSprintDay(6, 10)) == "Sprint, day 6 of 10")
    }

    @Test func countsUseTheRightPluralForm() {
        #expect(String(localized: TodayStrings.listItems(1)) == "1 item")
        #expect(String(localized: TodayStrings.listItems(7)) == "7 items")
        #expect(String(localized: TodayStrings.listUrgent(2)) == "2 urgent")
        #expect(String(localized: TodayStrings.noteCertificateExpires(1)) == "Certificate, 1 day")
        #expect(String(localized: TodayStrings.noteCertificateExpires(3)) == "Certificate, 3 days")
    }

    @Test func everyAreaHasAName() {
        for area in Area.allCases {
            #expect(String(localized: area.title) != "")
            #expect(!String(localized: area.title).contains("area."))
        }
    }
}

struct HeadItemTeamsTests {
    @Test func anItemForNoTeamInParticularIsForAllOfThem() {
        func teams(_ teams: [String]) -> String {
            HeadItem(id: "h", level: .incident, title: "t", teams: teams, detail: "", escalatedBy: nil, waiting: .zero).teamsText
        }
        #expect(teams([]) == String(localized: TodayStrings.headAllTeams))
        #expect(teams(["Data", "Mobile"]) == "Data and Mobile")
    }
}
