import EMCore
import PeopleComponent
import ScreenTesting
import SwiftUI
import Testing

@testable import PeopleUI

private struct Flaky: LoadPeople, LoadPeopleRollup, LoadPerson {
    let real = PeopleComponentAssembler(source: .sample(delay: .zero), audience: .engineeringManager(team: "Payments"))
    let first = FailOnce()

    func callAsFunction() async throws(PeopleError) -> PeopleOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadPeople()
    }

    func callAsFunction() async throws(PeopleError) -> PeopleRollup {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadPeopleRollup()
    }

    func callAsFunction(id: String) async throws(PeopleError) -> Person {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadPerson(id: id)
    }
}

/// The screens as they are drawn, with the component's own made-up data.
@MainActor
struct PeopleScreenTests {
    private let component = PeopleComponentAssembler(source: .sample(delay: .zero), audience: .engineeringManager(team: "Payments"))
    private let head = PeopleComponentAssembler(source: .sample(delay: .zero), audience: .headOfEngineering)
    private var assembler: PeopleUIAssembler { PeopleUIAssembler(peopleComponentAssembler: component) }

    @Test func showsTheTeamSuccessionAndHiring() async throws {
        let overview = try await component.loadPeople()
        let screen = HostedScreen(assembler.makePeopleScreen {})
        try await screen.waitFor(try #require(overview.people.first).name)
        for person in overview.people { #expect(screen.spoken.contains(person.name)) }
        for role in overview.succession { #expect(screen.spoken.contains(role.role)) }
        for stage in overview.hiring { #expect(screen.spoken.contains(String(localized: stage.kind.title))) }
    }

    @Test func choosingAPersonOpensTheirRecordAndPanel() async throws {
        for summary in try await component.loadPeople().people {
            let person = try await component.loadPerson(id: summary.id)
            let screen = HostedScreen(assembler.makePeopleScreen {})
            try await screen.press(summary.name)
            try await screen.waitFor(person.panelTitle)
            #expect(screen.title == summary.name)
            for goal in person.growthPlan { #expect(screen.spoken.contains(goal.title)) }
            for note in person.notes { #expect(screen.spoken.contains(note.text)) }
            for item in person.work { #expect(screen.spoken.contains(item.title)) }
            for action in person.actions { #expect(screen.spoken.contains(action.line)) }
            try await screen.press("Close panel")
            try await screen.waitUntilGone(person.panelTitle)
        }
    }

    @Test func anActionCanBeAddedFromAPersonsRecord() async throws {
        let person = try #require(try await component.loadPeople().people.first)
        var asked = 0
        let screen = HostedScreen(assembler.makePeopleScreen { asked += 1 })
        try await screen.press(person.name)
        try await screen.press("Add action")
        #expect(asked == 1)
    }

    @Test func theRollupShowsTeamsButNobodysName() async throws {
        let rollup = try await head.loadPeopleRollup()
        let screen = HostedScreen(NavigationStack {
            PeopleUIAssembler(peopleComponentAssembler: head).makePeopleRollupScreen()
        })
        try await screen.waitFor(try #require(rollup.teams.first).team)
        for team in rollup.teams { #expect(screen.spoken.contains(team.capacityText)) }
        for person in try await component.loadPeople().people { #expect(!screen.spoken.contains(person.name)) }
        for reason in ["leave", "Holiday", "Christmas"] {
            #expect(!screen.spoken.localizedCaseInsensitiveContains(reason))
        }
    }

    @Test func theHeadOfEngineeringIsToldTheyCannotSeePeople() async throws {
        let refused = String(localized: PeopleStrings.notPermitted)
        let list = HostedScreen(PeopleUIAssembler(peopleComponentAssembler: head).makePeopleScreen {})
        try await list.waitFor(refused)
        #expect(!list.spoken.contains("Try again"))

        let person = try #require(try await component.loadPeople().people.first)
        let record = HostedScreen(NavigationStack {
            PersonScreen(
                viewModel: RealPersonViewModel(id: person.id, loadPerson: head.loadPerson),
                route: PersonRoute(id: person.id, name: person.name)
            ) {}
        })
        try await record.waitFor(refused)
        #expect(!record.spoken.contains("Try again"))
    }

    @Test func tryAgainLoadsTheTeam() async throws {
        let screen = HostedScreen(NavigationStack {
            PeopleScreen(viewModel: RealPeopleViewModel(loadPeople: Flaky())) { _ in }
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await component.loadPeople().people.first).name)
    }

    @Test func tryAgainLoadsTheRollup() async throws {
        let screen = HostedScreen(NavigationStack {
            PeopleRollupScreen(viewModel: RealPeopleRollupViewModel(loadPeopleRollup: Flaky()))
        })
        try await screen.press("Try again")
        try await screen.waitFor(try #require(try await head.loadPeopleRollup().teams.first).team)
    }

    @Test func tryAgainLoadsThePerson() async throws {
        let person = try #require(try await component.loadPeople().people.first)
        let screen = HostedScreen(NavigationStack {
            PersonScreen(
                viewModel: RealPersonViewModel(id: person.id, loadPerson: Flaky()),
                route: PersonRoute(id: person.id, name: person.name)
            ) {}
        })
        try await screen.press("Try again")
        try await screen.waitFor(try await component.loadPerson(id: person.id).panelTitle)
    }

    @Test func aPersonWhoIsGoneOffersNoRetry() async throws {
        let screen = HostedScreen(NavigationStack {
            PersonScreen(
                viewModel: RealPersonViewModel(id: "nope", loadPerson: component.loadPerson),
                route: PersonRoute(id: "nope", name: "nope")
            ) {}
        })
        try await screen.waitFor(String(localized: PeopleStrings.recordGone))
        #expect(!screen.spoken.contains("Try again"))
    }

    @Test func theListSaysWhoIsOverdueAOneToOne() async throws {
        let people = try await component.loadPeople().people
        #expect(Set(people.map(\.oneToOneTone)).count > 1)
        let screen = HostedScreen(assembler.makePeopleScreen {})
        try await screen.waitFor(try #require(people.first).name)
        for person in people {
            #expect(try screen.row(person.name, columns: 6)[3] == HostedScreen.status(person.lastOneToOne.shortDateText, person.oneToOneTone))
        }
    }

    @Test func aRecordSaysWhichGoalsAndWorkNeedAttention() async throws {
        let leo = try await component.loadPerson(id: "leo")
        #expect(Set(leo.growthPlan.map(\.tone)).count > 1 && Set(leo.work.map(\.tone)).count > 1)
        let screen = HostedScreen(assembler.makePeopleScreen {})
        try await screen.press(leo.name)
        try await screen.waitFor(leo.panelTitle)
        for goal in leo.growthPlan {
            #expect(try screen.row(goal.title, columns: 3).last == HostedScreen.status(goal.status.text, goal.tone))
        }
        for item in leo.work {
            #expect(try screen.row(item.title, columns: 2) == [HostedScreen.status(item.statusText, item.tone)])
        }
    }

    @Test func theRollupSaysWhichTeamsAreShortOfPeople() async throws {
        let teams = try await head.loadPeopleRollup().teams
        #expect(Set(teams.map(\.capacityTone)).count > 1)
        let screen = HostedScreen(NavigationStack { PeopleUIAssembler(peopleComponentAssembler: head).makePeopleRollupScreen() })
        try await screen.waitFor(try #require(teams.first).team)
        for team in teams {
            #expect(try screen.row(team.team, columns: 5).last == HostedScreen.status(team.capacityText, team.capacityTone))
        }
    }
}
