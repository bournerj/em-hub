enum SessionRepositoryError: Error, Sendable {
    case unavailable
    case unknownAccount
}

/// Where accounts and the current sign-in are kept. The domain layer owns this
/// protocol; the data layer implements it, so use cases never know the source.
protocol SessionRepository: Sendable {
    func accounts() async throws(SessionRepositoryError) -> [Viewer]
    /// The signed-in account, if anyone is signed in.
    func currentAccountID() async throws(SessionRepositoryError) -> String?
    func signIn(accountID: String) async throws(SessionRepositoryError)
    func signOut() async throws(SessionRepositoryError)
}
