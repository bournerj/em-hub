import Foundation

/// Where security data comes from.
public enum SecuritySource: Sendable {
    /// Made-up data, after a pause for each load so the loading state can be
    /// seen. The scanners, the certificate inventory and the audit calendar
    /// will be further cases.
    case sample(delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class SecurityComponentAssembler: Sendable {
    public let loadSecurity: any LoadSecurity
    public let loadSecurityRollup: any LoadSecurityRollup

    public init(source: SecuritySource) {
        let repository: any SecurityRepository = switch source {
        case .sample(let delay): SampleSecurityRepository(delay: delay, now: { .now })
        }
        loadSecurity = LoadSecurityUseCase(repository: repository)
        let rollupRepository: any SecurityRollupRepository = switch source {
        case .sample(let delay): SampleSecurityRollupRepository(delay: delay, now: { .now })
        }
        loadSecurityRollup = LoadSecurityRollupUseCase(repository: rollupRepository)
    }
}
