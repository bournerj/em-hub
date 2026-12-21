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

    /// What is made up about a team, apart from its people. The sizes, open
    /// roles, capacity and gaps match the Head of Engineering's rollup.
    private struct TeamProfile {
        let openRoles: Int
        let capacity: Double
        /// Candidates at screening, interview and offer.
        let hiring: (screening: Int, interview: Int, offer: Int)
        /// The parts of the system only one person knows.
        let knowledge: [String]
        let succession: [SuccessionRole]
    }

    private static let profiles: [String: TeamProfile] = [
        "Payments": TeamProfile(
            openRoles: 1, capacity: 0.81, hiring: (6, 4, 0), knowledge: ["Ledger", "card vault"],
            succession: [
                SuccessionRole(id: "platform-lead", role: "Platform technical lead", successor: "Aisha Khan", readiness: .ready(months: 6...12)),
                SuccessionRole(id: "ledger-owner", role: "Ledger owner", successor: nil, readiness: .gap),
            ]
        ),
        "Identity": TeamProfile(
            openRoles: 1, capacity: 0.71, hiring: (4, 2, 1), knowledge: ["Token signing"],
            succession: [SuccessionRole(id: "sign-in-owner", role: "Sign-in owner", successor: nil, readiness: .gap)]
        ),
        "Mobile": TeamProfile(
            openRoles: 0, capacity: 0.74, hiring: (0, 0, 0), knowledge: ["App release signing"],
            succession: [
                SuccessionRole(id: "ios-lead", role: "iOS technical lead", successor: "Freya Lund", readiness: .ready(months: 3...6)),
            ]
        ),
        "Data": TeamProfile(
            openRoles: 0, capacity: 0.82, hiring: (0, 0, 0), knowledge: [],
            succession: [
                SuccessionRole(id: "pipeline-owner", role: "Pipeline owner", successor: "Hana Sato", readiness: .ready(months: 6...12)),
            ]
        ),
    ]

    /// One team's people and the figures worked out from them. A team that isn't
    /// known has nobody in it, rather than everybody.
    static func overview(now: Date, team: String) -> PeopleOverview {
        let people = people(now: now).filter { $0.team == team }
        let profile = profiles[team] ?? TeamProfile(openRoles: 0, capacity: 1, hiring: (0, 0, 0), knowledge: [], succession: [])
        let reviews = people.compactMap(\.probation)

        return PeopleOverview(
            metrics: [
                .init(kind: .teamSize, measure: .count(people.count), note: .openRoles(profile.openRoles), tone: .neutral),
                .init(kind: .capacityNextSprint, measure: .percent(profile.capacity), note: .holiday("Christmas"), tone: .warn),
                .init(kind: .hiring, measure: .count(profile.hiring.interview), note: .atInterview, tone: .neutral),
                .init(kind: .reviewsDue, measure: .count(reviews.count),
                      note: reviews.first.map { .review(.probation, due: $0.due) } ?? PeopleNote.none,
                      tone: reviews.isEmpty ? .good : .warn),
                .init(kind: .singlePointsOfKnowledge, measure: .count(profile.knowledge.count),
                      note: profile.knowledge.isEmpty ? PeopleNote.none : .knowledgeAreas(profile.knowledge),
                      tone: profile.knowledge.isEmpty ? .good : .bad),
            ],
            people: people.map(\.summaryRow),
            succession: profile.succession,
            openRoles: profile.openRoles,
            hiring: [
                HiringStage(kind: .screening, candidates: profile.hiring.screening),
                HiringStage(kind: .interview, candidates: profile.hiring.interview),
                HiringStage(kind: .offer, candidates: profile.hiring.offer),
            ]
        )
    }

    private static func person(
        _ id: String, _ name: String, team: String = "Payments", role: String, handle: String, specialism: String, goal: String,
        sinceOneToOne: Int, monthsInTeam: Int = 18, leave: LeavePeriod? = nil, now: Date
    ) -> Person {
        let first = String(name.split(separator: " ")[0])
        return Person(
            id: id, name: name, team: team, firstName: first, role: role, handle: handle, specialism: specialism, alsoKnows: [],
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
            id: "leo", name: "Leo Martin", team: "Payments", firstName: "Leo", role: "Engineer", handle: "leom", specialism: "Checkout web",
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
        return [successor, leo, priya, tom, mei, sam, dan, ines] + otherTeams(now: now)
    }

    /// The people in the teams other than Payments, in less detail.
    private static func otherTeams(now: Date) -> [Person] {
        let rows: [(team: String, name: String, role: String, specialism: String, goal: String, sinceOneToOne: Int)] = [
            ("Data", "Hana Sato", "Senior engineer", "Pipelines", "Lead the reporting rebuild", 4),
            ("Data", "Oscar Lindqvist", "Engineer", "Pipelines", "Own the partner feed", 9),
            ("Data", "Zara Ahmed", "Engineer", "Analytics", "Present at the data forum", 6),
            ("Data", "Pavel Novak", "Staff engineer", "Pipelines", "Mentor a new engineer", 11),
            ("Data", "Ruth Adeyemi", "Engineer", "Analytics", "Learn stream processing", 16),
            ("Data", "Callum Boyd", "Engineer", "Analytics", "Improve test coverage", 3),
            ("Identity", "Nadia Rossi", "Senior engineer", "Security", "Lead single sign-on", 5),
            ("Identity", "Femi Balogun", "Engineer", "Authentication", "Own the login service", 8),
            ("Identity", "Greta Holm", "Engineer", "Authentication", "Run a threat model", 13),
            ("Identity", "Viktor Popov", "Staff engineer", "Security", "Write the key rotation guide", 7),
            ("Identity", "Lucia Marin", "Engineer", "Authentication", "Lead one incident review", 18),
            ("Identity", "Joel Tan", "Engineer", "Security", "Join the on-call rota", 2),
            ("Identity", "Bea Whitlock", "Engineer", "Authentication", "Ship passkey sign-in", 10),
            ("Mobile", "Freya Lund", "Senior engineer", "iOS", "Grow into technical lead", 6),
            ("Mobile", "Marcus Webb", "Engineer", "Android", "Own the settings screen", 12),
            ("Mobile", "Yuki Mori", "Engineer", "iOS", "Lead an accessibility review", 4),
            ("Mobile", "Elena Costa", "Staff engineer", "Release", "Automate the store release", 9),
            ("Mobile", "Kofi Mensah", "Engineer", "Android", "Cut the crash rate", 15),
            ("Mobile", "Sofia Berg", "Engineer", "iOS", "Ship offline mode", 7),
            ("Mobile", "Arjun Rao", "Engineer", "Android", "Mentor an intern", 5),
            ("Mobile", "Clara Dubois", "Engineer", "Release", "Learn the build pipeline", 3),
            ("Mobile", "Owen Price", "Engineer", "iOS", "Lead a design review", 11),
        ]
        return rows.enumerated().map { index, row in
            let parts = row.name.lowercased().split(separator: " ")
            let person = person(
                parts.joined(separator: "-"), row.name, team: row.team, role: row.role,
                handle: "\(parts[0])\(parts[1].prefix(1))", specialism: row.specialism, goal: row.goal,
                sinceOneToOne: row.sinceOneToOne, monthsInTeam: 8 + index, now: now
            )
            let role = profiles[row.team]?.succession.first { $0.successor == row.name }?.role
            return role.map { Person.withSuccession(person, .successor(forRole: $0)) } ?? person
        }
    }
}

extension Person {
    /// A copy that is named as successor for a critical role.
    fileprivate static func withSuccession(_ person: Person, _ standing: SuccessionStanding) -> Person {
        Person(
            id: person.id, name: person.name, team: person.team, firstName: person.firstName, role: person.role, handle: person.handle,
            specialism: person.specialism, alsoKnows: person.alsoKnows, joined: person.joined, monthsInTeam: person.monthsInTeam,
            probation: person.probation, lastOneToOne: person.lastOneToOne, sinceLastOneToOne: person.sinceLastOneToOne,
            leave: person.leave, leaveDaysLeft: person.leaveDaysLeft, leaveDaysBooked: person.leaveDaysBooked,
            growthPlanAgreed: person.growthPlanAgreed, growthPlan: person.growthPlan, notes: person.notes, work: person.work,
            summary: person.summary, onCallFrom: person.onCallFrom, succession: standing, actions: person.actions
        )
    }
}
