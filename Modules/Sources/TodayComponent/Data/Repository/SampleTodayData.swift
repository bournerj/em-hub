import Foundation

/// The Today screen from the Paper design, as data. Titles and details are
/// written as a source system would supply them, so they are not translated.
///
/// Each team has its own, because an item can be about a person: only their own
/// manager may see it.
enum SampleTodayData {
    /// One team's headline figures. A team that isn't known has none.
    static func stats(for team: String) -> [HealthStat] {
        switch team {
        case "Payments": paymentsStats
        case "Identity": stats(leadTime: 2.1, sprint: 0.61, slas: 1, certificateDays: 12, spend: 410, change: 4, inToday: 6, size: 7)
        case "Mobile": stats(leadTime: 2.6, sprint: 0.52, slas: 0, certificateDays: 9, spend: 980, change: 12, inToday: 8, size: 9)
        case "Data": stats(leadTime: 2.3, sprint: 0.70, slas: 0, certificateDays: 40, spend: 1260, change: 3, inToday: 6, size: 6)
        default: []
        }
    }

    /// One team's items. A team that isn't known has none, rather than everyone's.
    static func items(for team: String) -> [AttentionItem] {
        switch team {
        case "Payments": paymentsItems
        case "Identity": identityItems
        case "Mobile": mobileItems
        case "Data": dataItems
        default: []
        }
    }

    private static func stats(
        leadTime: Double, sprint: Double, slas: Int, certificateDays: Int, spend: Decimal, change: Int, inToday: Int, size: Int
    ) -> [HealthStat] {
        [
            HealthStat(area: .engineering, figure: .days(leadTime), note: .leadTimeImproving, tone: .good),
            HealthStat(area: .delivery, figure: .percent(sprint), note: .sprintDay(8, of: 10), tone: .neutral),
            HealthStat(area: .service, figure: .count(slas), note: .slasDueToday, tone: slas > 0 ? .bad : .good),
            HealthStat(area: .security, figure: .count(1), note: .certificateExpires(inDays: certificateDays),
                       tone: certificateDays < 14 ? .warn : .neutral),
            HealthStat(area: .finance, figure: .money(spend, currencyCode: "GBP"), note: .yesterdayChange(percent: change),
                       tone: change >= 10 ? .warn : .neutral),
            HealthStat(area: .people, figure: .ratio(inToday, of: size), note: .peopleInToday, tone: .neutral),
        ]
    }

    private static let paymentsStats = [
        HealthStat(area: .engineering, figure: .days(1.8), note: .leadTimeImproving, tone: .good),
        HealthStat(area: .delivery, figure: .percent(0.68), note: .sprintDay(8, of: 10), tone: .neutral),
        HealthStat(area: .service, figure: .count(2), note: .slasDueToday, tone: .bad),
        HealthStat(area: .security, figure: .count(1), note: .certificateExpires(inDays: 3), tone: .warn),
        HealthStat(area: .finance, figure: .money(1940, currencyCode: "GBP"), note: .yesterdayChange(percent: 48), tone: .bad),
        HealthStat(area: .people, figure: .ratio(7, of: 8), note: .peopleInToday, tone: .neutral),
    ]

    private static let paymentsItems = [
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

    private static func overdueOneToOne(_ id: String, _ name: String) -> AttentionItem {
        AttentionItem(
            id: "one-to-one-\(id)", level: .soon, area: .people,
            title: "No 1:1 for over two weeks", detail: name,
            summary: "The last 1:1 was more than two weeks ago.",
            owner: .you, waiting: nil, facts: [Fact(.person, .text(name))]
        )
    }

    private static let identityItems = [
        AttentionItem(
            id: "sup-2304", level: .now, area: .service,
            title: "Priority 2 ticket breaches SLA in 4 hours",
            detail: "Password reset emails arriving late",
            summary: "Reset emails take up to 20 minutes for some customers. The mail queue is being checked.",
            owner: .person("Femi B."), waiting: .hours(4),
            facts: [
                Fact(.ticket, .text("SUP-2304")),
                Fact(.slaLeft, .duration(.hours(4))),
                Fact(.owner, .text("Femi B.")),
                Fact(.service, .text("login-service")),
            ]
        ),
        AttentionItem(
            id: "idn-231", level: .today, area: .delivery,
            title: "Payments is waiting for the token endpoint",
            detail: "IDN-231 single sign-on handover",
            summary: "The Payments team cannot finish its handover until the new token endpoint is published.",
            owner: .person("Nadia R."), waiting: .hours(96),
            facts: [
                Fact(.workItem, .text("IDN-231")),
                Fact(.owner, .text("Nadia R.")),
            ]
        ),
        overdueOneToOne("lucia-marin", "Lucia M."),
    ]

    private static let mobileItems = [
        AttentionItem(
            id: "crash-android", level: .now, area: .service,
            title: "Crash-free sessions below target on Android",
            detail: "99.6% against a 99.8% target",
            summary: "The latest Android release crashes when the settings screen is rotated.",
            owner: .person("Marcus W."), waiting: .hours(20),
            facts: [
                Fact(.service, .text("android-app")),
                Fact(.owner, .text("Marcus W.")),
            ]
        ),
        AttentionItem(
            id: "cert-ios", level: .today, area: .security,
            title: "App signing certificate expires in 9 days",
            detail: "iOS distribution certificate",
            summary: "No new version can be sent to the App Store once the certificate expires.",
            owner: .person("Elena C."), waiting: .hours(24),
            facts: [
                Fact(.certificate, .text("iOS distribution")),
                Fact(.expiresIn, .duration(.hours(216))),
                Fact(.owner, .text("Elena C.")),
            ]
        ),
        overdueOneToOne("kofi-mensah", "Kofi M."),
    ]

    private static let dataItems = [
        AttentionItem(
            id: "dat-118", level: .today, area: .delivery,
            title: "DAT-118 blocked for 2 days",
            detail: "Waiting on access to the partner feed",
            summary: "The partner event feed cannot be tested until the partner grants access.",
            owner: .person("Oscar L."), waiting: .hours(48),
            facts: [
                Fact(.workItem, .text("DAT-118")),
                Fact(.owner, .text("Oscar L.")),
                Fact(.blockedFor, .duration(.hours(48))),
            ]
        ),
        AttentionItem(
            id: "prs-pipelines", level: .today, area: .engineering,
            title: "Three pull requests waiting over 48 hours",
            detail: "data-pipelines",
            summary: "Three pull requests on data-pipelines have been open for review for more than two days.",
            owner: .team, waiting: .hours(60),
            facts: [
                Fact(.repository, .text("data-pipelines")),
                Fact(.openPullRequests, .count(3)),
                Fact(.longestWait, .duration(.hours(60))),
            ]
        ),
        overdueOneToOne("ruth-adeyemi", "Ruth A."),
    ]
}

extension Duration {
    static func hours(_ hours: Int) -> Duration {
        .seconds(hours * 3600)
    }
}
