import Observation
import SessionComponent

/// What the sign-in screen needs from its view model.
public protocol SignInViewModel: AnyObject, Observable {
    var state: SignInState { get }
    /// Loads the accounts the first time the screen is shown.
    func load() async
    func signIn(accountID: String) async
    /// Erases all the test data. The app then builds the sign-in screen again.
    func resetTestData() async
}

public struct SignInState: Equatable {
    public enum Accounts: Equatable {
        case loading
        case loaded([Viewer])
        case failed
    }

    public var accounts: Accounts = .loading
    /// The account being signed in as, while it happens.
    public var signingInID: String?
    /// Signing in did not work.
    public var signInFailed = false
    /// The test data is being erased.
    public var isResetting = false
    /// Different for each success, so VoiceOver announces it every time.
    public var announcement: SignInAnnouncement?

    public init() {}
}

public struct SignInAnnouncement: Equatable {
    public let id: Int
    /// Who signed in, or nil when the announcement is that the test data was reset.
    public let name: String?
}

@Observable
final class RealSignInViewModel: SignInViewModel {
    private(set) var state = SignInState()

    @ObservationIgnored private let listAccounts: any ListAccounts
    @ObservationIgnored private let signInUseCase: any SignIn
    @ObservationIgnored private let onSignedIn: @MainActor (Viewer) -> Void
    @ObservationIgnored private let onResetTestData: @MainActor () async -> Void
    @ObservationIgnored private var announcements = 0

    /// - Parameter didReset: The screen is being shown straight after a reset, so say so.
    init(
        listAccounts: any ListAccounts,
        signIn: any SignIn,
        didReset: Bool = false,
        onSignedIn: @escaping @MainActor (Viewer) -> Void,
        onResetTestData: @escaping @MainActor () async -> Void = {}
    ) {
        self.listAccounts = listAccounts
        signInUseCase = signIn
        self.onSignedIn = onSignedIn
        self.onResetTestData = onResetTestData
        if didReset {
            announcements += 1
            state.announcement = SignInAnnouncement(id: announcements, name: nil)
        }
    }

    func resetTestData() async {
        guard !state.isResetting else { return }
        state.isResetting = true
        await onResetTestData()
        // The app builds a new sign-in screen, so this one is about to go away.
        state.isResetting = false
    }

    func load() async {
        if case .loaded = state.accounts { return }
        state.accounts = .loading
        do {
            state.accounts = .loaded(try await listAccounts())
        } catch {
            state.accounts = .failed
        }
    }

    func signIn(accountID: String) async {
        guard state.signingInID == nil else { return }
        state.signingInID = accountID
        state.signInFailed = false
        defer { state.signingInID = nil }
        do {
            let viewer = try await signInUseCase(accountID: accountID)
            announcements += 1
            state.announcement = SignInAnnouncement(id: announcements, name: viewer.name)
            onSignedIn(viewer)
        } catch {
            state.signInFailed = true
        }
    }
}
