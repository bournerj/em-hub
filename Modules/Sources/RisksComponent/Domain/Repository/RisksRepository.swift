import Foundation

enum RisksRepositoryError: Error, Sendable {
    case unavailable
    case notFound
}

/// Where the risk and decision log comes from. It returns every team's entries;
/// the use case decides what each audience may see.
protocol RisksRepository: Sendable {
    func risks() async throws(RisksRepositoryError) -> [Risk]
    func decisions() async throws(RisksRepositoryError) -> [Decision]
    /// One risk by id, or nil if there is none. For checking a change is allowed.
    func risk(id: String) async throws(RisksRepositoryError) -> Risk?
    func setLevel(id: String, level: RiskLevel) async throws(RisksRepositoryError)
    /// Adds a step to the end of the risk's mitigation.
    func addMitigation(id: String, step: String) async throws(RisksRepositoryError)
    /// Records that the Head of Engineering has seen the risk, now.
    func acknowledge(id: String) async throws(RisksRepositoryError)
}
