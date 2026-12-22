import Foundation
import Testing

@testable import PeopleComponent

struct PersonSummaryTests {
    private func growthGoal(_ goals: [(String, GoalStatus)]) -> String {
        Person(
            id: "p", name: "P", team: "t", firstName: "P", role: "", handle: "", specialism: "", alsoKnows: [], joined: .now,
            monthsInTeam: 1, probation: nil, lastOneToOne: .now, sinceLastOneToOne: .zero, leave: nil, leaveDaysLeft: 0,
            leaveDaysBooked: 0, growthPlanAgreed: .now,
            growthPlan: goals.map { GrowthGoal(id: $0.0, title: $0.0, by: .now, status: $0.1) },
            notes: [], work: [], summary: "", onCallFrom: nil, succession: .notNamed, actions: []
        ).summaryRow.growthGoal
    }

    @Test func theListShowsTheFirstGoalStillToDo() {
        #expect(growthGoal([("a", .done), ("b", .onTrack)]) == "b")
        #expect(growthGoal([("a", .done), ("b", .done)]) == "a")
        #expect(growthGoal([]) == "")
    }
}
