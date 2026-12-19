import Foundation
import PeopleComponent
import Testing

@testable import PeopleUI

private struct StubLoadPeople: LoadPeople {
    var result: Result<PeopleOverview, PeopleError>

    func callAsFunction() async throws(PeopleError) -> PeopleOverview {
        try result.get()
    }
}

private struct StubLoadPerson: LoadPerson {
    var result: Result<Person, PeopleError>

    func callAsFunction(id: String) async throws(PeopleError) -> Person {
        try result.get()
    }
}

private let overview = PeopleOverview(metrics: [], people: [], succession: [], openRoles: 0, hiring: [])

@MainActor
struct PeopleViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = RealPeopleViewModel(loadPeople: StubLoadPeople(result: .success(overview)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = RealPeopleViewModel(loadPeople: StubLoadPeople(result: .success(overview)))
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func aViewerWhoMayNotSeePeopleGetsNotPermitted() async {
        let viewModel = RealPeopleViewModel(loadPeople: StubLoadPeople(result: .failure(.notPermitted)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.notPermitted))
        let person = RealPersonViewModel(id: "x", loadPerson: StubLoadPerson(result: .failure(.notPermitted)))
        await person.load()
        #expect(person.state == .failed(.notPermitted))
    }

    @Test func aMissingPersonIsNotFound() async {
        let viewModel = RealPersonViewModel(id: "x", loadPerson: StubLoadPerson(result: .failure(.notFound)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.notFound))
    }
}
