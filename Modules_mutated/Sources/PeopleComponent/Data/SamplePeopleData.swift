import EMCore
import Foundation

private extension Duration {
    static func days(_ n: Int) -> Duration { .seconds(n * 86400) }
}

enum SamplePeopleData {
    private static let calendar = Calendar.current

    private static func today(_ now: Date) -> Date { calendar.startOfDay(for: now) }

    private static func daysAgo(_ n: Int, now: Date) -> Date {
        calendar.date(byAdding: .day, value: -n, to: today(now)) ?? now
    }

    /// The next time a calendar date comes round, today included.
    private static func next(month: Int, day: Int, now: Date) -> Date {
        let year = calendar.component(.year, from: now)
        return [year, year + 1]
            .compactMap { calendar.date(from: DateComponents(year: $0, month: month, day: day)) }
            .first { $0 >= today(now) } ?? today(now)
    }

    /// The last time a calendar date came round, today included.
    private static func previous(month: Int, day: Int, now: Date) -> Date {
        let year = calendar.component(.year, from: now)
        return [year, year - 1]
            .compactMap { calendar.date(from: DateComponents(year: $0, month: month, day: day)) }
            .first { $0 <= today(now) } ?? today(now)
    }

    private static func firstOfMonth(monthsAgo: Int, now: Date) -> Date {
        let back = calendar.date(byAdding: .month, value: -monthsAgo, to: now) ?? now
        return calendar.date(from: calendar.dateComponents([.year, .month], from: back)) ?? back
    }

    private static func leave(_ from: (Int, Int), _ to: (Int, Int), now: Date) -> LeavePeriod {
        let start = next(month: from.0, day: from.1, now: now)
        let end = calendar.date(from: DateComponents(
            year: calendar.component(.year, from: start), month: to.0, day: to.1
        )) ?? start
        return LeavePeriod(start: start, end: end)
    }

    static func overview(now: Date) -> PeopleOverview {
        let people = people(now: now)
        let hiring = [
            HiringStage(kind: .screening, candidates: 6),
            HiringStage(kind: .interview, candidates: 4),
            HiringStage(kind: .offer, candidates: 0),
        ]
        let reviews = people.compactMap(\.probation)
        let knowledge = ["Ledger", "card vault"]
        let openRoles = 1

        return PeopleOverview(
            metrics: [
                .init(kind: .teamSize, measure: .count(people.count), note: .openRoles(openRoles), tone: .neutral),
                .init(kind: .capacityNextSprint, measure: .percent(0.81), note: .holiday("Christmas"), tone: .warn),
                .init(kind: .hiring, measure: .count(hiring.first { $0.kind == .interview }?.candidates ?? 0), note: .atInterview, tone: .neutral),
                .init(kind: .reviewsDue, measure: .count(reviews.count),
                      note: reviews.first.map { .review(.probation, due: $0.due) } ?? PeopleNote.none,
                      tone: reviews.isEmpty ? .good : .warn),
                .init(kind: .singlePointsOfKnowledge, measure: .count(knowledge.count), note: .knowledgeAreas(knowledge),
                      tone: knowledge.isEmpty ? .good : .bad),
            ],
            people: people.map(\.summaryRow),
            succession: [
                SuccessionRole(id: "platform-lead", role: "Platform technical lead", successor: "Aisha Khan", readiness: .ready(months: 6...12)),
                SuccessionRole(id: "ledger-owner", role: "Ledger owner", successor: nil, readiness: .gap),
            ],
            openRoles: openRoles,
            hiring: hiring
        )
    }

    private static func person(
        _ id: String, _ name: String, role: String, handle: String, specialism: String, goal: String,
        sinceOneToOne: Int, monthsInTeam: Int = 18, leave: LeavePeriod? = nil, now: Date
    ) -> Person {
        let first = String(name.split(separator: " ")[0])
        return Person(
            id: id, name: name, firstName: first, role: role, handle: handle, specialism: specialism, alsoKnows: [],
            joined: firstOfMonth(monthsAgo: monthsInTeam, now: now), monthsInTeam: monthsInTeam, probation: nil,
            lastOneToOne: daysAgo(sinceOneToOne, now: now), sinceLastOneToOne: .days(sinceOneToOne),
            leave: leave, leaveDaysLeft: 12, leaveDaysBooked: leave == nil ? 0 : 4,
            growthPlanAgreed: previous(month: 10, day: 14, now: now),
            growthPlan: [GrowthGoal(id: "\(id)-g1", title: goal, by: next(month: 6, day: 30, now: now), status: .onTrack)],
            notes: [], work: [], summary: "", onCallFrom: nil, succession: .notNamed, actions: []
        )
    }

    static func people(now: Date) -> [Person] {
        let aisha = person("aisha", "Aisha Khan", role: "Senior engineer", handle: "aishak", specialism: "Payments API",
                           goal: "Lead a cross-team design", sinceOneToOne: 7, monthsInTeam: 30,
                           leave: leave((12, 22), (12, 31), now: now), now: now)
        let priya = person("priya", "Priya Nair", role: "Engineer", handle: "priyan", specialism: "Checkout web",
                           goal: "Accessibility specialist", sinceOneToOne: 8, monthsInTeam: 14,
                           leave: leave((12, 24), (12, 28), now: now), now: now)
        let tom = person("tom", "Tom Baker", role: "Staff engineer", handle: "tomb", specialism: "Platform",
                         goal: "Mentor two engineers", sinceOneToOne: 3, monthsInTeam: 40,
                         leave: leave((12, 29), (12, 31), now: now), now: now)

        let leo = Person(
            id: "leo", name: "Leo Martin", firstName: "Leo", role: "Engineer", handle: "leom", specialism: "Checkout web",
            alsoKnows: ["Release process"], joined: firstOfMonth(monthsAgo: 5, now: now), monthsInTeam: 5,
            probation: ProbationReview(due: next(month: 12, day: 21, now: now), writeUpStarted: false),
            lastOneToOne: daysAgo(21, now: now), sinceLastOneToOne: .days(21), leave: nil, leaveDaysLeft: 6, leaveDaysBooked: 0,
            growthPlanAgreed: previous(month: 10, day: 14, now: now),
            growthPlan: [
                GrowthGoal(id: "g1", title: "Pass probation", by: next(month: 12, day: 31, now: now), status: .due),
                GrowthGoal(id: "g2", title: "Own a feature end to end", by: next(month: 3, day: 31, now: now), status: .onTrack),
                GrowthGoal(id: "g3", title: "Lead one incident review", by: next(month: 6, day: 30, now: now), status: .notStarted),
            ],
            notes: [
                OneToOneNote(id: "n1", text: "Wants more design work. Pair with Tom on the address form.", date: daysAgo(21, now: now)),
                OneToOneNote(id: "n2", text: "Settling in well. Unsure about on-call expectations.", date: daysAgo(35, now: now)),
                OneToOneNote(id: "n3", text: "First pull requests merged. Agreed growth goals.", date: previous(month: 10, day: 14, now: now)),
            ],
            work: [
                CurrentWork(id: "w1", title: "PAY-495 New address form", status: .inProgress),
                CurrentWork(id: "w2", title: "checkout-web · Retry on 3DS timeout", status: .waiting(.days(3))),
            ],
            summary: "Probation ends this month. The review needs writing before the holiday.",
            onCallFrom: next(month: 12, day: 21, now: now), succession: .notNamed,
            actions: [
                OpenAction(id: "a1", title: "Write probation review", due: next(month: 12, day: 21, now: now)),
                OpenAction(id: "a2", title: "Book a 1:1 this week", due: nil),
            ]
        )

        let mei = person("mei", "Mei Chen", role: "Engineer", handle: "meic", specialism: "Mobile",
                         goal: "Ship the first mobile feature", sinceOneToOne: 10, monthsInTeam: 9, now: now)
        let sam = person("sam", "Sam Okafor", role: "Engineer", handle: "samo", specialism: "Platform",
                         goal: "Own the deploy pipeline", sinceOneToOne: 6, monthsInTeam: 22, now: now)
        let dan = person("dan", "Dan Reid", role: "Senior engineer", handle: "danr", specialism: "Ledger",
                         goal: "Document the ledger", sinceOneToOne: 12, monthsInTeam: 36, now: now)
        let ines = person("ines", "Ines Silva", role: "Engineer", handle: "iness", specialism: "Payments API",
                          goal: "Pass the first on-call rota", sinceOneToOne: 5, monthsInTeam: 7, now: now)

        let successor = Person.withSuccession(aisha, .successor(forRole: "Platform technical lead"))
        return [successor, leo, priya, tom, mei, sam, dan, ines]
    }
}

extension Person {
    /// A copy that is named as successor for a critical role.
    fileprivate static func withSuccession(_ person: Person, _ standing: SuccessionStanding) -> Person {
        Person(
            id: person.id, name: person.name, firstName: person.firstName, role: person.role, handle: person.handle,
            specialism: person.specialism, alsoKnows: person.alsoKnows, joined: person.joined, monthsInTeam: person.monthsInTeam,
            probation: person.probation, lastOneToOne: person.lastOneToOne, sinceLastOneToOne: person.sinceLastOneToOne,
            leave: person.leave, leaveDaysLeft: person.leaveDaysLeft, leaveDaysBooked: person.leaveDaysBooked,
            growthPlanAgreed: person.growthPlanAgreed, growthPlan: person.growthPlan, notes: person.notes, work: person.work,
            summary: person.summary, onCallFrom: person.onCallFrom, succession: standing, actions: person.actions
        )
    }
}
