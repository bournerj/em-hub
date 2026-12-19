import Synchronization

/// Runs a piece of async setup once, however many callers ask. Repositories use
/// it to migrate and seed their tables before the first read or write.
public final class OneTimeSetup: Sendable {
    private let work: @Sendable () async throws -> Void
    private let task = Mutex<Task<Void, any Error>?>(nil)

    public init(_ work: @escaping @Sendable () async throws -> Void) {
        self.work = work
    }

    /// Waits for the setup, starting it if this is the first call. A failure is
    /// remembered and thrown again, since retrying a half-run migration is unsafe.
    public func run() async throws {
        let current = task.withLock { task -> Task<Void, any Error> in
            if let task { return task }
            let created = Task { [work] in try await work() }
            task = created
            return created
        }
        try await current.value
    }
}
