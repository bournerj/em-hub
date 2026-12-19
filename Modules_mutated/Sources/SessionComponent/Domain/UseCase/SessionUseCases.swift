/// Every account that can sign in, engineering managers first.
public protocol ListAccounts: Sendable {
    func callAsFunction() async throws(SessionError) -> [Viewer]
}

/// Who is signed in, or nil if nobody is.
public protocol GetViewer: Sendable {
    func callAsFunction() async throws(SessionError) -> Viewer?
}

/// Signs in as an account and remembers it for the next launch.
public protocol SignIn: Sendable {
    func callAsFunction(accountID: String) async throws(SessionError) -> Viewer
}

/// Signs out, so the next launch asks who is using the app.
public protocol SignOut: Sendable {
    func callAsFunction() async throws(SessionError)
}

private func mapped(_ error: SessionRepositoryError) -> SessionError {
    switch error {
    case .unavailable: .unavailable
    case .unknownAccount: .unknownAccount
    }
}

struct ListAccountsUseCase: ListAccounts {
    let repository: any SessionRepository

    func callAsFunction() async throws(SessionError) -> [Viewer] {
        do { return try await repository.accounts() } catch { throw mapped(error) }
    }
}

struct GetViewerUseCase: GetViewer {
    let repository: any SessionRepository

    func callAsFunction() async throws(SessionError) -> Viewer? {
        do {
            guard let id = try await repository.currentAccountID() else { return nil }
            // An account that has since disappeared means nobody is signed in.
            return try await repository.accounts().first { $0.id == id }
        } catch {
            throw mapped(error)
        }
    }
}

struct SignInUseCase: SignIn {
    let repository: any SessionRepository

    func callAsFunction(accountID: String) async throws(SessionError) -> Viewer {
        do throws(SessionRepositoryError) {
            let accounts = try await repository.accounts()
            guard let viewer = accounts.first(where: { $0.id == accountID }) else { throw .unknownAccount }
            try await repository.signIn(accountID: accountID)
            return viewer
        } catch {
            throw mapped(error)
        }
    }
}

struct SignOutUseCase: SignOut {
    let repository: any SessionRepository

    func callAsFunction() async throws(SessionError) {
        do { try await repository.signOut() } catch { throw mapped(error) }
    }
}
