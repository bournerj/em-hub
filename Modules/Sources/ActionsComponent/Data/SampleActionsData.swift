import Foundation

enum SampleActionsData {
    private static func action(_ id: String, _ title: String, _ source: ActionSource, inDays days: Int, now: Date) -> OpenAction {
        let calendar = Calendar.current
        let due = calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: now)) ?? now
        return OpenAction(id: id, title: title, source: source, due: due, dueIn: .seconds(days * 86400))
    }

    /// A manager's list is about their own team, because an action can be about a
    /// person. A team that isn't known has none.
    static func actions(for audience: ActionsAudience, now: Date) -> [OpenAction] {
        switch audience {
        case .engineeringManager(team: "Payments"):
            [
                action("ledger-owner", "Assign an owner to the ledger cost spike", .area(.finance), inDays: 0, now: now),
                action("pay-482", "Ask Identity team for a date on PAY-482", .area(.delivery), inDays: 0, now: now),
                action("leo-review", "Write Leo’s probation review", .area(.people), inDays: 4, now: now),
                action("holiday-cover", "Agree holiday cover for 24 to 28 December", .area(.risks), inDays: 4, now: now),
                action("access-review", "Start the production access review", .area(.security), inDays: 14, now: now),
            ]
        case .engineeringManager(team: "Identity"):
            [
                action("token-endpoint", "Give Payments a date for the token endpoint", .area(.delivery), inDays: 0, now: now),
                action("lucia-one-to-one", "Book a 1:1 with Lucia", .area(.people), inDays: 2, now: now),
                action("key-rotation", "Review the key rotation guide", .area(.security), inDays: 10, now: now),
            ]
        case .engineeringManager(team: "Mobile"):
            [
                action("android-crash", "Decide whether to roll back the Android release", .area(.service), inDays: 0, now: now),
                action("kofi-one-to-one", "Book a 1:1 with Kofi", .area(.people), inDays: 2, now: now),
                action("signing-certificate", "Renew the app signing certificate", .area(.security), inDays: 7, now: now),
            ]
        case .engineeringManager(team: "Data"):
            [
                action("partner-access", "Chase the partner for feed access", .area(.delivery), inDays: 0, now: now),
                action("ruth-one-to-one", "Book a 1:1 with Ruth", .area(.people), inDays: 2, now: now),
                action("storage-costs", "Review storage costs for January", .area(.finance), inDays: 12, now: now),
            ]
        case .engineeringManager:
            []
        case .headOfEngineering:
            [
                action("passkey-priority", "Agree passkey priority across Payments and Mobile", .escalation, inDays: 0, now: now),
                action("ledger-cover", "Reply to Sam about ledger cover", .escalation, inDays: 1, now: now),
                action("budget-overrun", "Confirm December budget overrun with finance", .area(.finance), inDays: 4, now: now),
            ]
        }
    }
}
