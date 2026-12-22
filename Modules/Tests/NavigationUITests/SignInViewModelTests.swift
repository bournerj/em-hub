import SessionComponent
import Testing

@testable import NavigationUI

private nonisolated let sam = Viewer(id: "sam", name: "Sam Okafor", role: .engineeringManager(team: "Payments"), reportsTo: "morgan")
private nonisolated let morgan = Viewer(id: "morgan", name: "Morgan Ellis", role: .headOfEngineering(teamCount: 4))

private struct StubListAccounts: ListAccounts {
    var result: Result<[Viewer], SessionError>

    func callAsFunction() async throws(SessionError) -> [Viewer] { try result.get() }
}

private struct StubSignIn: SignIn {
    var fails: SessionError?

    func callAsFunction(accountID: String) async throws(SessionError) -> Viewer {
        if let fails { throw fails }
        return accountID == "sam" ? sam : morgan
    }
}

@MainActor
private final class Recorder {
    var signedIn: [Viewer] = []
}

@MainActor
struct SignInViewModelTests {
    private func makeViewModel(
        accounts: Result<[Viewer], SessionError> = .success([sam, morgan]), signInFails: SessionError? = nil,
        recorder: Recorder = Recorder()
    ) -> RealSignInViewModel {
        RealSignInViewModel(
            listAccounts: StubListAccounts(result: accounts), signIn: StubSignIn(fails: signInFails),
            onSignedIn: { recorder.signedIn.append($0) }, onResetTestData: {}
        )
    }

    @Test func startsLoadingThenListsTheAccounts() async {
        let viewModel = makeViewModel()
        #expect(viewModel.state.accounts == .loading)
        await viewModel.load()
        #expect(viewModel.state.accounts == .loaded([sam, morgan]))
    }

    @Test func showsAFailureToLoad() async {
        let viewModel = makeViewModel(accounts: .failure(.unavailable))
        await viewModel.load()
        #expect(viewModel.state.accounts == .failed)
    }

    @Test func signingInTellsTheAppAndAnnounces() async {
        let recorder = Recorder()
        let viewModel = makeViewModel(recorder: recorder)
        await viewModel.signIn(accountID: "morgan")
        #expect(recorder.signedIn == [morgan])
        #expect(viewModel.state.announcement?.name == "Morgan Ellis")
        #expect(viewModel.state.signingInID == nil && !viewModel.state.signInFailed)
    }

    @Test func aFailedSignInSaysSoAndSignsNobodyIn() async {
        let recorder = Recorder()
        let viewModel = makeViewModel(signInFails: .unavailable, recorder: recorder)
        await viewModel.signIn(accountID: "sam")
        #expect(recorder.signedIn.isEmpty && viewModel.state.signInFailed)
    }

    @Test func eachAnnouncementIsDistinctSoRepeatsAreSpoken() async {
        let viewModel = makeViewModel()
        await viewModel.signIn(accountID: "sam")
        let first = viewModel.state.announcement?.id
        await viewModel.signIn(accountID: "sam")
        #expect(viewModel.state.announcement?.id != first)
    }
}

@MainActor
struct ResetTestDataTests {
    @Test func resettingTellsTheAppAndStopsShowingProgress() async {
        var resets = 0
        let viewModel = RealSignInViewModel(
            listAccounts: StubListAccounts(result: .success([sam])), signIn: StubSignIn(), onSignedIn: { _ in },
            onResetTestData: { resets += 1 }
        )
        await viewModel.resetTestData()
        #expect(resets == 1 && !viewModel.state.isResetting)
    }

    @Test func aScreenShownAfterAResetAnnouncesIt() {
        let viewModel = RealSignInViewModel(
            listAccounts: StubListAccounts(result: .success([])), signIn: StubSignIn(), didReset: true, onSignedIn: { _ in }, onResetTestData: {}
        )
        #expect(viewModel.state.announcement != nil && viewModel.state.announcement?.name == nil)
    }

    @Test func anOrdinaryScreenAnnouncesNothing() {
        let viewModel = RealSignInViewModel(
            listAccounts: StubListAccounts(result: .success([])), signIn: StubSignIn(), onSignedIn: { _ in }, onResetTestData: {}
        )
        #expect(viewModel.state.announcement == nil)
    }
}
