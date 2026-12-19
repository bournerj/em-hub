import Foundation

enum SampleActionsData {
    private static func action(_ id: String, _ title: String, _ source: ActionSource, inDays days: Int, now: Date) -> OpenAction {
        let calendar = Calendar.current
        let due = calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: now)) ?? now
        return OpenAction(id: id, title: title, source: source, due: due, dueIn: .seconds(days * 86400))
    }

    static func actions(for audience: ActionsAudience, now: Date) -> [OpenAction] {
        switch audience {
        case .engineeringManager:
            [
                action("ledger-owner", "Assign an owner to the ledger cost spike", .area(.finance), inDays: 0, now: now),
                action("pay-482", "Ask Identity team for a date on PAY-482", .area(.delivery), inDays: 0, now: now),
                action("leo-review", "Write Leo’s probation review", .area(.people), inDays: 4, now: now),
                action("holiday-cover", "Agree holiday cover for 24 to 28 December", .area(.risks), inDays: 4, now: now),
                action("access-review", "Start the production access review", .area(.security), inDays: 14, now: now),
            ]
        case .headOfEngineering:
            [
                action("passkey-priority", "Agree passkey priority across Payments and Mobile", .escalation, inDays: 0, now: now),
                action("ledger-cover", "Reply to Sam about ledger cover", .escalation, inDays: 1, now: now),
                action("budget-overrun", "Confirm December budget overrun with finance", .area(.finance), inDays: 4, now: now),
            ]
        }
    }
}
