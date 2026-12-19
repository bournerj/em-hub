import LocalStore

/// Where accounts and the sign-in come from.
public enum SessionSource: Sendable {
    /// Made-up accounts kept in the local database. Real sign-in through the
    /// company's identity provider will be a further case.
    case local(LocalDatabase)
}

/// Wires up this component's internals and exposes only its use cases.
public final class SessionComponentAssembler: Sendable {
    public let listAccounts: any ListAccounts
    public let getViewer: any GetViewer
    public let signIn: any SignIn
    public let signOut: any SignOut

    public init(source: SessionSource) {
        let repository: any SessionRepository = switch source {
        case .local(let database): LocalSessionRepository(database: database)
        }
        listAccounts = ListAccountsUseCase(repository: repository)
        getViewer = GetViewerUseCase(repository: repository)
        signIn = SignInUseCase(repository: repository)
        signOut = SignOutUseCase(repository: repository)
    }
}
