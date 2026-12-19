import Foundation

enum SamplePeopleRollupData {
    static func rollup(now: Date) -> PeopleRollup {
        PeopleRollup(
            teams: [
                TeamPeople(team: "Data", size: 6, openRoles: 0, specialisms: ["Pipelines", "analytics"], capacity: 0.82),
                TeamPeople(team: "Identity", size: 7, openRoles: 1, specialisms: ["Authentication", "security"], capacity: 0.71),
                TeamPeople(team: "Mobile", size: 9, openRoles: 0, specialisms: ["iOS", "Android", "release"], capacity: 0.74),
                TeamPeople(team: "Payments", size: 8, openRoles: 1, specialisms: ["Payments API", "web", "platform"], capacity: 0.81),
            ],
            gaps: [TeamSuccessionGaps(team: "Identity", count: 1), TeamSuccessionGaps(team: "Payments", count: 1)],
            candidatesInPipeline: 17,
            candidatesAtOffer: 1,
            capacityReason: "Christmas leave"
        )
    }
}
