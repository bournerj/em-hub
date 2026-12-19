// swiftformat:disable all
// swiftlint:disable all

import Foundation

/// The Today screen from the Paper design, as data. Titles and details are
/// written as a source system would supply them, so they are not translated.
enum SampleTodayData {
    static let stats = [
        HealthStat(area: .engineering, figure: .days(1.8), note: .leadTimeImproving, tone: .good),
        HealthStat(area: .delivery, figure: .percent(0.68), note: .sprintDay(8, of: 10), tone: .neutral),
        HealthStat(area: .service, figure: .count(2), note: .slasDueToday, tone: .bad),
        HealthStat(area: .security, figure: .count(1), note: .certificateExpires(inDays: 3), tone: .warn),
        HealthStat(area: .finance, figure: .money(1940, currencyCode: "GBP"), note: .yesterdayChange(percent: 48), tone: .bad),
        HealthStat(area: .people, figure: .ratio(7, of: 8), note: .peopleInToday, tone: .neutral),
    ]

    static let items = [
        AttentionItem(
            id: "sup-2291", level: .now, area: .service,
            title: "Priority 2 ticket breaches SLA in 3 hours",
            detail: "Refunds failing for one merchant",
            summary: "Refunds fail for one merchant when the amount has a partial tax line. A fix is in review.",
            owner: .person("Priya N."), waiting: .hours(5),
            facts: [
                Fact(.ticket, .text("SUP-2291")),
                Fact(.slaLeft, .duration(.hours(3))),
                Fact(.owner, .text("Priya N.")),
                Fact(.service, .text("payments-api")),
                Fact(.linkedWork, .text("PAY-501")),
            ]
        ),
        AttentionItem(
            id: "cost-ledger", level: .now, area: .finance,
            title: "Cloud spend spiked on ledger-service",
            detail: "£612 yesterday against a £240 average",
            summary: "Daily cost is more than double its average and nobody owns the spike yet.",
            owner: .unassigned, waiting: .hours(9),
            facts: [
                Fact(.service, .text("ledger-service")),
                Fact(.yesterday, .money(612, currencyCode: "GBP")),
                Fact(.average, .money(240, currencyCode: "GBP")),
            ]
        ),
        AttentionItem(
            id: "cert-vault", level: .today, area: .security,
            title: "Card vault certificate expires in 3 days",
            detail: "api.payments certificate",
            summary: "The certificate for the card vault expires on Sunday. Renewing needs a change window.",
            owner: .person("Tom B."), waiting: .hours(24),
            facts: [
                Fact(.certificate, .text("api.payments")),
                Fact(.expiresIn, .duration(.hours(72))),
                Fact(.owner, .text("Tom B.")),
            ]
        ),
        AttentionItem(
            id: "pay-482", level: .today, area: .delivery,
            title: "PAY-482 blocked for 4 days",
            detail: "Waiting on Identity team",
            summary: "The SSO handover is waiting for the Identity team to publish the new token endpoint.",
            owner: .person("Aisha K."), waiting: .hours(96),
            facts: [
                Fact(.workItem, .text("PAY-482")),
                Fact(.waitingOn, .text("Identity team")),
                Fact(.owner, .text("Aisha K.")),
                Fact(.blockedFor, .duration(.hours(96))),
            ]
        ),
        AttentionItem(
            id: "prs-checkout", level: .today, area: .engineering,
            title: "Two pull requests waiting over 48 hours",
            detail: "checkout-web",
            summary: "Two pull requests on checkout-web have been open for review for more than two days.",
            owner: .team, waiting: .hours(48),
            facts: [
                Fact(.repository, .text("checkout-web")),
                Fact(.openPullRequests, .count(2)),
                Fact(.longestWait, .duration(.hours(72))),
            ]
        ),
        AttentionItem(
            id: "probation-leo", level: .soon, area: .people,
            title: "Probation review due next week",
            detail: "Leo M.",
            summary: "The probation review needs writing before the holiday.",
            owner: .you, waiting: nil,
            facts: [
                Fact(.person, .text("Leo M.")),
                Fact(.dueIn, .duration(.hours(168))),
            ]
        ),
        AttentionItem(
            id: "licence-flags", level: .soon, area: .finance,
            title: "Feature flag licence renews 4 January",
            detail: "Feature flag service",
            summary: "The feature flag licence renews automatically unless cancelled.",
            owner: .you, waiting: nil,
            facts: [
                Fact(.renews, .date(Date(timeIntervalSince1970: 1_799_020_800))),
                Fact(.costPerYear, .money(4800, currencyCode: "GBP")),
            ]
        ),
    ]
}

extension Duration {
    static func hours(_ hours: Int) -> Duration {
        .seconds(hours * 3600)
    }
}
