import Foundation

/// Every piece of user-visible text in FinanceUI, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
///
/// Strings that take a value (a name, a count) are functions. The catalog
/// holds the sentence with a placeholder (`%@`, `%lld`); the default value in
/// code is only the value itself, so there's no English here. Counts use the
/// catalog's plural variations, so each language gets its own plural rules.
enum FinanceStrings {

    /// Title of the Finance screen, at the top of the window.
    static let title = LocalizedStringResource(
        "finance.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Finance screen, at the top of the window."
    )

    /// Title of the chart of what each month cost.
    static let trendTitle = LocalizedStringResource(
        "finance.chart.trend_title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the chart of what each month cost."
    )

    /// Under the last bar of the monthly cost chart: this month so far costs more than the same days last month. The first %@ is the month name, the second the cost so far, the third the percentage such as '3%'.
    static func trendEndMore(_ a: String, _ b: String, _ c: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.trend_end_more",
            defaultValue: "\(a) \(b) \(c)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the last bar of the monthly cost chart: this month so far costs more than the same days last month. The first %@ is the month name, the second the cost so far, the third the percentage such as '3%'."
        )
    }

    /// Under the last bar of the monthly cost chart: this month so far costs less than the same days last month. The first %@ is the month name, the second the cost so far, the third the percentage such as '3%'.
    static func trendEndLess(_ a: String, _ b: String, _ c: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.trend_end_less",
            defaultValue: "\(a) \(b) \(c)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the last bar of the monthly cost chart: this month so far costs less than the same days last month. The first %@ is the month name, the second the cost so far, the third the percentage such as '3%'."
        )
    }

    /// Under the last bar of the monthly cost chart: this month so far costs about the same as the same days last month. The first %@ is the month name, the second the cost so far.
    static func trendEndSame(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.trend_end_same",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the last bar of the monthly cost chart: this month so far costs about the same as the same days last month. The first %@ is the month name, the second the cost so far."
        )
    }

    /// Under the last bar of the monthly cost chart when there is no earlier month to compare with. The first %@ is the month name, the second the cost so far.
    static func trendEndNoComparison(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.trend_end_no_comparison",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the last bar of the monthly cost chart when there is no earlier month to compare with. The first %@ is the month name, the second the cost so far."
        )
    }

    /// Read aloud for the monthly cost chart, after its title. The first %@ is the first month shown, the second the last month shown, the third a sentence about the month so far.
    static func trendSummary(_ a: String, _ b: String, _ c: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.trend_summary",
            defaultValue: "\(a) \(b) \(c)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Read aloud for the monthly cost chart, after its title. The first %@ is the first month shown, the second the last month shown, the third a sentence about the month so far."
        )
    }

    /// Beside the Finance title. %@ is the name of the month, such as 'December'.
    static func subtitleMonth(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.subtitle.month",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside the Finance title. %@ is the name of the month, such as 'December'."
        )
    }

    /// Beside the Finance title while the month is not known yet.
    static let subtitleLoading = LocalizedStringResource(
        "finance.subtitle.loading",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside the Finance title while the month is not known yet."
    )

    /// Shown with a spinner while the Finance screen loads.
    static let loadingScreen = LocalizedStringResource(
        "finance.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the Finance screen loads."
    )

    /// Shown when the Finance screen could not load.
    static let loadFailed = LocalizedStringResource(
        "finance.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the Finance screen could not load."
    )

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "finance.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Name of a finance figure: what everything cost yesterday. Shown above its amount.
    static let metricYesterday = LocalizedStringResource(
        "finance.metric.yesterday",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a finance figure: what everything cost yesterday. Shown above its amount."
    )

    /// Name of a finance figure: what everything has cost so far this month. Shown above its amount.
    static let metricMonthToDate = LocalizedStringResource(
        "finance.metric.month_to_date",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a finance figure: what everything has cost so far this month. Shown above its amount."
    )

    /// Name of a finance figure: what the month is expected to cost in total. Shown above its amount.
    static let metricForecast = LocalizedStringResource(
        "finance.metric.forecast",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a finance figure: what the month is expected to cost in total. Shown above its amount."
    )

    /// Name of a finance figure: what it costs to process 1,000 payments. Shown above its amount.
    static let metricCostPerThousandPayments = LocalizedStringResource(
        "finance.metric.cost_per_thousand_payments",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a finance figure: what it costs to process 1,000 payments. Shown above its amount."
    )

    /// Name of a finance figure: what has been spent on AI tools this month. Shown above its amount.
    static let metricAiSpend = LocalizedStringResource(
        "finance.metric.ai_spend",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a finance figure: what has been spent on AI tools this month. Shown above its amount."
    )

    /// Name of a figure on one service's page: what the service cost yesterday.
    static let recordCostYesterday = LocalizedStringResource(
        "finance.record.metric.cost_yesterday",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a figure on one service's page: what the service cost yesterday."
    )

    /// Name of a figure on one service's page: how much of the time the service was running.
    static let recordUptime = LocalizedStringResource(
        "finance.record.metric.uptime",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a figure on one service's page: how much of the time the service was running."
    )

    /// Name of a figure on one service's page: how long the slowest 5% of responses take. 'p95' is the standard abbreviation.
    static let recordResponseP95 = LocalizedStringResource(
        "finance.record.metric.response_p95",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a figure on one service's page: how long the slowest 5% of responses take. 'p95' is the standard abbreviation."
    )

    /// Name of a figure on one service's page: how much of the allowed downtime for the month is still unused.
    static let recordErrorBudgetLeft = LocalizedStringResource(
        "finance.record.metric.error_budget_left",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a figure on one service's page: how much of the allowed downtime for the month is still unused."
    )

    /// Under a cost: how far above the usual daily cost it is. %@ is a percentage such as '48%'.
    static func noteAboveAverage(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.above_average",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a cost: how far above the usual daily cost it is. %@ is a percentage such as '48%'."
        )
    }

    /// Under a cost: the usual daily cost. %@ is an amount such as '£240'.
    static func noteAverage(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.average",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a cost: the usual daily cost. %@ is an amount such as '£240'."
        )
    }

    /// Under a month's cost: the days it covers. The first %@ is the first day, such as '1', the second the last day, such as '16 December'.
    static func noteMonthRange(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.month_range",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a month's cost: the days it covers. The first %@ is the first day, such as '1', the second the last day, such as '16 December'."
        )
    }

    /// Under the forecast: the budget for the month. %@ is an amount such as '£41,000'.
    static func noteBudget(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.budget",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the forecast: the budget for the month. %@ is an amount such as '£41,000'."
        )
    }

    /// Under a figure that has gone up. %@ is the earlier value.
    static func noteUpFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.up_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has gone up. %@ is the earlier value."
        )
    }

    /// Under a figure that has gone down. %@ is the earlier value.
    static func noteDownFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.down_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has gone down. %@ is the earlier value."
        )
    }

    /// Under a figure: it covers the month so far.
    static let noteMonthToDate = LocalizedStringResource(
        "finance.note.month_to_date",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a figure: it covers the month so far."
    )

    /// Under a figure that has a target. %@ is the target such as '99.9%'.
    static func noteTarget(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.target",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has a target. %@ is the target such as '99.9%'."
        )
    }

    /// Under a figure that has not changed.
    static let noteLevel = LocalizedStringResource(
        "finance.note.level",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a figure that has not changed."
    )

    /// Under a figure: it covers this month.
    static let noteThisMonth = LocalizedStringResource(
        "finance.note.this_month",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a figure: it covers this month."
    )

    /// A length of time in milliseconds. %@ is the number.
    static func unitMilliseconds(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.unit.milliseconds",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in milliseconds. %@ is the number."
        )
    }

    /// Title of the chart of what everything cost each day.
    static let chartTitle = LocalizedStringResource(
        "finance.chart.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the chart of what everything cost each day."
    )

    /// Title of the chart of what one service cost each day. The first %@ is the first day such as '1', the second the last day such as '16 December'.
    static func chartRecordTitle(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.record_title",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Title of the chart of what one service cost each day. The first %@ is the first day such as '1', the second the last day such as '16 December'."
        )
    }

    /// Under the last bar of the chart when that day cost far more than usual. The first %@ is the date such as '16 Dec', the second the amount such as '£1,940'.
    static func chartSpikeTotal(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.spike_total",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the last bar of the chart when that day cost far more than usual. The first %@ is the date such as '16 Dec', the second the amount such as '£1,940'."
        )
    }

    /// Under the last bar of the chart when that day cost far more than usual. %@ is the date such as '16 Dec'.
    static func chartSpike(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.spike",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the last bar of the chart when that day cost far more than usual. %@ is the date such as '16 Dec'."
        )
    }

    /// What VoiceOver reads for the chart when the last day was a spike. The first %@ is the usual daily cost such as '£1,311', the second the date such as '16 December'.
    static func chartSummarySpike(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.summary_spike",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What VoiceOver reads for the chart when the last day was a spike. The first %@ is the usual daily cost such as '£1,311', the second the date such as '16 December'."
        )
    }

    /// What VoiceOver reads for the chart when no day was a spike. %@ is the usual daily cost such as '£1,311'.
    static func chartSummarySteady(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.chart.summary_steady",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "What VoiceOver reads for the chart when no day was a spike. %@ is the usual daily cost such as '£1,311'."
        )
    }

    /// Heading of the table of what each service costs.
    static let sectionServices = LocalizedStringResource(
        "finance.section.services",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of what each service costs."
    )

    /// Beside a heading: how many services are listed, the most expensive first. %lld is the number.
    static func metaServices(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.meta.services",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside a heading: how many services are listed, the most expensive first. %lld is the number."
        )
    }

    /// Column heading: a service.
    static let columnService = LocalizedStringResource(
        "finance.column.service",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a service."
    )

    /// Column heading: the usual daily cost.
    static let columnAverage = LocalizedStringResource(
        "finance.column.average",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the usual daily cost."
    )

    /// Column heading: what something cost yesterday.
    static let columnYesterday = LocalizedStringResource(
        "finance.column.yesterday",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: what something cost yesterday."
    )

    /// Column heading: what something has cost this month.
    static let columnMonth = LocalizedStringResource(
        "finance.column.month",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: what something has cost this month."
    )

    /// Heading of the table of paid software licences.
    static let sectionLicences = LocalizedStringResource(
        "finance.section.licences",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of paid software licences."
    )

    /// Beside a heading: the list covers the next 60 days.
    static let metaLicences = LocalizedStringResource(
        "finance.meta.licences",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the list covers the next 60 days."
    )

    /// Column heading: a software product.
    static let columnProduct = LocalizedStringResource(
        "finance.column.product",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a software product."
    )

    /// Column heading: what something costs for a year.
    static let columnYearly = LocalizedStringResource(
        "finance.column.yearly",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: what something costs for a year."
    )

    /// Column heading: the date a licence renews.
    static let columnRenews = LocalizedStringResource(
        "finance.column.renews",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the date a licence renews."
    )

    /// Beside a service's name. %@ is the team that owns it.
    static func recordSubtitle(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.record.subtitle",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside a service's name. %@ is the team that owns it."
        )
    }

    /// Shown with a spinner while one service's page loads.
    static let recordLoading = LocalizedStringResource(
        "finance.record.loading",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while one service's page loads."
    )

    /// Shown when one service's page could not load.
    static let recordFailed = LocalizedStringResource(
        "finance.record.error_load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when one service's page could not load."
    )

    /// Shown when the service no longer exists.
    static let recordGone = LocalizedStringResource(
        "finance.record.error_not_found",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the service no longer exists."
    )

    /// Heading of the table of what caused a cost spike.
    static let sectionDrivers = LocalizedStringResource(
        "finance.section.drivers",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of what caused a cost spike."
    )

    /// Beside a heading: each resource's cost yesterday against its usual cost.
    static let metaDrivers = LocalizedStringResource(
        "finance.meta.drivers",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: each resource's cost yesterday against its usual cost."
    )

    /// Column heading: a cloud resource such as a database.
    static let columnResource = LocalizedStringResource(
        "finance.column.resource",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a cloud resource such as a database."
    )

    /// Heading of the table of things that changed around the time of a spike.
    static let sectionEvents = LocalizedStringResource(
        "finance.section.events",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of things that changed around the time of a spike."
    )

    /// Beside a heading: the things listed may have caused the spike.
    static let metaEvents = LocalizedStringResource(
        "finance.meta.events",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the things listed may have caused the spike."
    )

    /// Column heading: something that happened.
    static let columnEvent = LocalizedStringResource(
        "finance.column.event",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: something that happened."
    )

    /// Column heading: when something happened.
    static let columnWhen = LocalizedStringResource(
        "finance.column.when",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: when something happened."
    )

    /// When something happened. The first %@ is the date such as '16 Dec', the second the time such as '02:00'.
    static func eventTime(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.event.time",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "When something happened. The first %@ is the date such as '16 Dec', the second the time such as '02:00'."
        )
    }

    /// Name of a finance figure: the total budget for the month. Shown above its amount.
    static let metricBudget = LocalizedStringResource(
        "finance.metric.budget",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a finance figure: the total budget for the month. Shown above its amount."
    )

    /// Name of a finance figure: how many unusual cost spikes there were this month. Shown above its number.
    static let metricSpikes = LocalizedStringResource(
        "finance.metric.spikes",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a finance figure: how many unusual cost spikes there were this month. Shown above its number."
    )

    /// Under the forecast: it is above the budget. %@ is a percentage such as '5%'.
    static func noteOverBudget(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.over_budget",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the forecast: it is above the budget. %@ is a percentage such as '5%'."
        )
    }

    /// Under the forecast: it is below the budget. %@ is a percentage such as '2%'.
    static func noteUnderBudget(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.under_budget",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the forecast: it is below the budget. %@ is a percentage such as '2%'."
        )
    }

    /// Under the forecast: it matches the budget.
    static let noteOnBudget = LocalizedStringResource(
        "finance.note.on_budget",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under the forecast: it matches the budget."
    )

    /// Under the budget figure: the month it covers. %@ is the month's name, such as 'December'.
    static func noteMonthName(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.month_name",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the budget figure: the month it covers. %@ is the month's name, such as 'December'."
        )
    }

    /// Under the spikes figure: how many have a reason recorded. %lld is the number.
    static func noteExplained(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.note.explained",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the spikes figure: how many have a reason recorded. %lld is the number."
        )
    }

    /// Heading of the table of what each team spends.
    static let sectionSpendByTeam = LocalizedStringResource(
        "finance.section.spend_by_team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of what each team spends."
    )

    /// Beside a heading: shared services are counted once, under the team that owns them.
    static let metaSharedOnce = LocalizedStringResource(
        "finance.meta.shared_once",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: shared services are counted once, under the team that owns them."
    )

    /// Column heading: a team.
    static let columnTeam = LocalizedStringResource(
        "finance.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team."
    )

    /// Column heading: what a team has spent so far this month.
    static let columnMonthToDate = LocalizedStringResource(
        "finance.column.month_to_date",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: what a team has spent so far this month."
    )

    /// Column heading: what a team is forecast to spend this month.
    static let columnForecast = LocalizedStringResource(
        "finance.column.forecast",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: what a team is forecast to spend this month."
    )

    /// Column heading: what a team planned to spend this month.
    static let columnBudget = LocalizedStringResource(
        "finance.column.budget",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: what a team planned to spend this month."
    )

    /// Column heading: how far the forecast is from the budget.
    static let columnDifference = LocalizedStringResource(
        "finance.column.difference",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how far the forecast is from the budget."
    )

    /// A team's forecast is above its budget. %@ is a percentage such as '3%'.
    static func differenceOver(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.difference.over",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A team's forecast is above its budget. %@ is a percentage such as '3%'."
        )
    }

    /// A team's forecast is below its budget. %@ is a percentage such as '1%'.
    static func differenceUnder(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.difference.under",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A team's forecast is below its budget. %@ is a percentage such as '1%'."
        )
    }

    /// A team's forecast matches its budget.
    static let differenceLevel = LocalizedStringResource(
        "finance.difference.level",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A team's forecast matches its budget."
    )

    /// Heading of the table of unusual cost spikes.
    static let sectionSpikes = LocalizedStringResource(
        "finance.section.spikes",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of unusual cost spikes."
    )

    /// Beside a heading: the list covers this month.
    static let metaThisMonth = LocalizedStringResource(
        "finance.meta.this_month",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the list covers this month."
    )

    /// Column heading: how far above the usual daily cost a spike was.
    static let columnAboveAverage = LocalizedStringResource(
        "finance.column.above_average",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how far above the usual daily cost a spike was."
    )

    /// Column heading: the reason for a spike, if one has been given.
    static let columnExplained = LocalizedStringResource(
        "finance.column.explained",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the reason for a spike, if one has been given."
    )

    /// A spike in the table. The first %@ is the service such as 'ledger-service', the second the date such as '16 Dec'.
    static func spikeLine(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "finance.spike.line",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A spike in the table. The first %@ is the service such as 'ledger-service', the second the date such as '16 Dec'."
        )
    }

    /// A spike has no reason recorded yet.
    static let spikeNotYet = LocalizedStringResource(
        "finance.spike.not_yet",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A spike has no reason recorded yet."
    )

}
