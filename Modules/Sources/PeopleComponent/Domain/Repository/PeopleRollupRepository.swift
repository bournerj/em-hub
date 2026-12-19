import Foundation

/// Where the cross-team people figures come from.
protocol PeopleRollupRepository: Sendable {
    func rollup() async throws(PeopleRepositoryError) -> PeopleRollup
}
