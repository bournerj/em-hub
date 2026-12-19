import Foundation

/// Every piece of user-visible text in EngineeringUI, as a typed key into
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
enum EngineeringStrings {

    /// Title of the Engineering screen, at the top of the window.
    static let title = LocalizedStringResource(
        "engineering.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Engineering screen, at the top of the window."
    )

    /// Short description beside the Engineering title for the Head of Engineering: each team is compared only with its own past.
    static let subtitleRollup = LocalizedStringResource(
        "engineering.subtitle.rollup",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the Engineering title for the Head of Engineering: each team is compared only with its own past."
    )

    /// Heading of the table of delivery measures for each team.
    static let sectionPerformanceByTeam = LocalizedStringResource(
        "engineering.section.performance_by_team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of delivery measures for each team."
    )

    /// Beside a heading: the figure in brackets is the change on the previous 90 days.
    static let metaChangeOnPrevious = LocalizedStringResource(
        "engineering.meta.change_on_previous",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the figure in brackets is the change on the previous 90 days."
    )

    /// Column heading: a team.
    static let columnTeam = LocalizedStringResource(
        "engineering.column.team",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a team."
    )

    /// Column heading: how long changes take to reach production.
    static let columnLeadTime = LocalizedStringResource(
        "engineering.column.lead_time",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how long changes take to reach production."
    )

    /// Column heading: how often a team releases to production.
    static let columnDeploys = LocalizedStringResource(
        "engineering.column.deploys",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how often a team releases to production."
    )

    /// Column heading: the share of releases that caused a failure.
    static let columnChangeFailures = LocalizedStringResource(
        "engineering.column.change_failures",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the share of releases that caused a failure."
    )

    /// Column heading: how long a team takes to recover from a failure.
    static let columnRecovery = LocalizedStringResource(
        "engineering.column.recovery",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how long a team takes to recover from a failure."
    )

    /// Column heading: the team's score in the developer experience survey.
    static let columnDxi = LocalizedStringResource(
        "engineering.column.dxi",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the team's score in the developer experience survey."
    )

    /// A table cell with its change. The first %@ is the value such as '3.0 days', the second the change such as '-0.2'.
    static func cellWithChange(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.cell.with_change",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A table cell with its change. The first %@ is the value such as '3.0 days', the second the change such as '-0.2'."
        )
    }

    /// Heading of the table of old software that must be replaced or upgraded.
    static let sectionTechDebt = LocalizedStringResource(
        "engineering.section.tech_debt",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of old software that must be replaced or upgraded."
    )

    /// Beside a heading: the list covers every team.
    static let metaAcrossAllTeams = LocalizedStringResource(
        "engineering.meta.across_all_teams",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the list covers every team."
    )

    /// Column heading: when something must be done by.
    static let columnDeadline = LocalizedStringResource(
        "engineering.column.deadline",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: when something must be done by."
    )

    /// A deadline: it must be done before the current migration ends.
    static let deadlineBeforeMigration = LocalizedStringResource(
        "engineering.deadline.before_migration",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A deadline: it must be done before the current migration ends."
    )

    /// Short description beside the Engineering title.
    static let subtitle = LocalizedStringResource(
        "engineering.subtitle",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Short description beside the Engineering title."
    )

    /// Shown with a spinner while the Engineering screen loads.
    static let loadingScreen = LocalizedStringResource(
        "engineering.loading.screen",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while the Engineering screen loads."
    )

    /// Shown when the Engineering screen could not load.
    static let loadFailed = LocalizedStringResource(
        "engineering.error.load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the Engineering screen could not load."
    )

    /// Button that tries loading again.
    static let tryAgain = LocalizedStringResource(
        "engineering.action.try_again",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Button that tries loading again."
    )

    /// Heading above the seven performance figures.
    static let sectionPerformance = LocalizedStringResource(
        "engineering.section.performance",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading above the seven performance figures."
    )

    /// Heading of the table of repositories.
    static let sectionRepositories = LocalizedStringResource(
        "engineering.section.repositories",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of repositories."
    )

    /// How many repositories the team has, such as '14 repos'. %lld is the number.
    static func repositoryCount(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repositories.count",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "How many repositories the team has, such as '14 repos'. %lld is the number."
        )
    }

    /// How many repositories the table shows, such as '3 shown'. %lld is the number.
    static func repositoriesShown(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repositories.shown",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "How many repositories the table shows, such as '3 shown'. %lld is the number."
        )
    }

    /// Joins two short notes beside a heading, such as '14 repos · 3 shown'. Each %@ is one note.
    static func metaJoined(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.meta.joined",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Joins two short notes beside a heading, such as '14 repos · 3 shown'. Each %@ is one note."
        )
    }

    /// Heading of the table of pull requests waiting for review.
    static let sectionReview = LocalizedStringResource(
        "engineering.section.review",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of pull requests waiting for review."
    )

    /// Beside a heading: the list is sorted with the longest wait first.
    static let metaOldestFirst = LocalizedStringResource(
        "engineering.meta.oldest_first",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the list is sorted with the longest wait first."
    )

    /// Heading of the table of engineers.
    static let sectionEngineers = LocalizedStringResource(
        "engineering.section.engineers",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of engineers."
    )

    /// Heading of the table of dependencies and tooling.
    static let sectionTooling = LocalizedStringResource(
        "engineering.section.tooling",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of the table of dependencies and tooling."
    )

    /// Beside a heading: the list looks at the next 90 days.
    static let metaNext90Days = LocalizedStringResource(
        "engineering.meta.next_90_days",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the list looks at the next 90 days."
    )

    /// Column heading: the name of a repository.
    static let columnRepository = LocalizedStringResource(
        "engineering.column.repository",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the name of a repository."
    )

    /// Column heading: how many pull requests are open. Short.
    static let columnOpenPullRequests = LocalizedStringResource(
        "engineering.column.open_pull_requests",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many pull requests are open. Short."
    )

    /// Column heading: whether the main branch builds.
    static let columnMainBuild = LocalizedStringResource(
        "engineering.column.main_build",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: whether the main branch builds."
    )

    /// Column heading: how many tests fail at random.
    static let columnFlakyTests = LocalizedStringResource(
        "engineering.column.flaky_tests",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how many tests fail at random."
    )

    /// Column heading: a pull request, with its repository.
    static let columnPullRequest = LocalizedStringResource(
        "engineering.column.pull_request",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a pull request, with its repository."
    )

    /// Column heading: who wrote it.
    static let columnAuthor = LocalizedStringResource(
        "engineering.column.author",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: who wrote it."
    )

    /// Column heading: how long it has waited.
    static let columnWaiting = LocalizedStringResource(
        "engineering.column.waiting",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how long it has waited."
    )

    /// Column heading: a person's name.
    static let columnName = LocalizedStringResource(
        "engineering.column.name",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a person's name."
    )

    /// Column heading: a person's GitHub username.
    static let columnGithub = LocalizedStringResource(
        "engineering.column.github",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a person's GitHub username."
    )

    /// Column heading: what a person mainly works on.
    static let columnFocus = LocalizedStringResource(
        "engineering.column.focus",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: what a person mainly works on."
    )

    /// Column heading: a dependency or tool.
    static let columnItem = LocalizedStringResource(
        "engineering.column.item",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: a dependency or tool."
    )

    /// Column heading: where a dependency or tool stands.
    static let columnStatus = LocalizedStringResource(
        "engineering.column.status",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: where a dependency or tool stands."
    )

    /// The main branch builds and its tests pass.
    static let buildPassing = LocalizedStringResource(
        "engineering.build.passing",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The main branch builds and its tests pass."
    )

    /// The main branch fails to build or its tests fail.
    static let buildFailing = LocalizedStringResource(
        "engineering.build.failing",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The main branch fails to build or its tests fail."
    )

    /// A GitHub username with its @. %@ is the username without the @.
    static func githubHandle(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.github.handle",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A GitHub username with its @. %@ is the username without the @."
        )
    }

    /// A pull request in the review table: the repository, then the title. The first %@ is the repository, the second the title.
    static func pullRequestInRepository(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.pull_request.in_repository",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A pull request in the review table: the repository, then the title. The first %@ is the repository, the second the title."
        )
    }

    /// A runtime or database in use. The first %@ is its name and version, such as 'Node 22', the second the repository that uses it.
    static func toolingRuntime(_ a: String, _ b: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.tooling.runtime",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A runtime or database in use. The first %@ is its name and version, such as 'Node 22', the second the repository that uses it."
        )
    }

    /// How many engineers use the AI assistant each week.
    static let toolingAssistant = LocalizedStringResource(
        "engineering.tooling.assistant",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "How many engineers use the AI assistant each week."
    )

    /// Something must be upgraded by a date. %@ is a month, such as 'April'.
    static func toolingUpgradeBy(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.tooling.upgrade_by",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Something must be upgraded by a date. %@ is a month, such as 'April'."
        )
    }

    /// The vendor will soon stop supporting it.
    static let toolingEndOfLife = LocalizedStringResource(
        "engineering.tooling.end_of_life",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "The vendor will soon stop supporting it."
    )

    /// How many engineers use something. The first %lld is how many, the second how many engineers there are.
    static func toolingAdoption(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.tooling.adoption",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "How many engineers use something. The first %lld is how many, the second how many engineers there are."
        )
    }

    /// A rate per week, such as '3.4 / wk'. %@ is the number.
    static func unitPerWeek(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.unit.per_week",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A rate per week, such as '3.4 / wk'. %@ is the number."
        )
    }

    /// A rate per day, such as '4.2 / day'. %@ is the number.
    static func unitPerDay(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.unit.per_day",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A rate per day, such as '4.2 / day'. %@ is the number."
        )
    }

    /// A length of time in days, such as '1.8 days'. %@ is the number.
    static func unitDays(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.unit.days",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in days, such as '1.8 days'. %@ is the number."
        )
    }

    /// A length of time in minutes, such as '42 min'. %@ is the number.
    static func unitMinutes(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.unit.minutes",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A length of time in minutes, such as '42 min'. %@ is the number."
        )
    }

    /// Under a figure that has gone up. %@ is the earlier value, such as '3.1' or '6%'.
    static func noteRaisedFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.note.raised_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has gone up. %@ is the earlier value, such as '3.1' or '6%'."
        )
    }

    /// Under a figure that has gone down. %@ is the earlier value, such as '2.3 days'.
    static func noteLoweredFrom(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.note.lowered_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has gone down. %@ is the earlier value, such as '2.3 days'."
        )
    }

    /// Under a figure that has not changed.
    static let noteLevel = LocalizedStringResource(
        "engineering.note.level",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Under a figure that has not changed."
    )

    /// Under a survey score that has risen. The first %lld is the points gained, the second the quarter number, such as 3 for Q3.
    static func noteRaisedSince(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.note.raised_since",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a survey score that has risen. The first %lld is the points gained, the second the quarter number, such as 3 for Q3."
        )
    }

    /// Under a figure that has a target. %@ is the target, such as '60%'.
    static func noteTarget(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.note.target",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a figure that has a target. %@ is the target, such as '60%'."
        )
    }

    /// Name of a performance measure, with its group in front: 'Speed · Diffs per engineer'. Shown above its figure.
    static let metricDiffsPerEngineer = LocalizedStringResource(
        "engineering.metric.diffs_per_engineer",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a performance measure, with its group in front: 'Speed · Diffs per engineer'. Shown above its figure."
    )

    /// Name of a performance measure, with its group in front: 'Speed · Lead time for changes'. Shown above its figure.
    static let metricLeadTime = LocalizedStringResource(
        "engineering.metric.lead_time",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a performance measure, with its group in front: 'Speed · Lead time for changes'. Shown above its figure."
    )

    /// Name of a performance measure, with its group in front: 'DORA · Deployment frequency'. Shown above its figure.
    static let metricDeploymentFrequency = LocalizedStringResource(
        "engineering.metric.deployment_frequency",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a performance measure, with its group in front: 'DORA · Deployment frequency'. Shown above its figure."
    )

    /// Name of a performance measure, with its group in front: 'Quality · Change failure rate'. Shown above its figure.
    static let metricChangeFailureRate = LocalizedStringResource(
        "engineering.metric.change_failure_rate",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a performance measure, with its group in front: 'Quality · Change failure rate'. Shown above its figure."
    )

    /// Name of a performance measure, with its group in front: 'Quality · Recovery time'. Shown above its figure.
    static let metricRecoveryTime = LocalizedStringResource(
        "engineering.metric.recovery_time",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a performance measure, with its group in front: 'Quality · Recovery time'. Shown above its figure."
    )

    /// Name of a performance measure, with its group in front: 'Effectiveness · DXI survey'. Shown above its figure.
    static let metricDxiSurvey = LocalizedStringResource(
        "engineering.metric.dxi_survey",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a performance measure, with its group in front: 'Effectiveness · DXI survey'. Shown above its figure."
    )

    /// Name of a performance measure, with its group in front: 'Impact · New capability work'. Shown above its figure.
    static let metricNewCapabilityWork = LocalizedStringResource(
        "engineering.metric.new_capability_work",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of a performance measure, with its group in front: 'Impact · New capability work'. Shown above its figure."
    )

    /// Under a repository's name: which team owns it. %@ is the team's name.
    static func repositoryOwnedBy(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repository.owned_by",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a repository's name: which team owns it. %@ is the team's name."
        )
    }

    /// Shown with a spinner while a repository loads.
    static let loadingRepository = LocalizedStringResource(
        "engineering.repository.loading",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown with a spinner while a repository loads."
    )

    /// Shown when a repository could not load.
    static let repositoryFailed = LocalizedStringResource(
        "engineering.repository.error_load_failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when a repository could not load."
    )

    /// Shown when the repository no longer exists.
    static let repositoryGone = LocalizedStringResource(
        "engineering.repository.error_not_found",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown when the repository no longer exists."
    )

    /// Name of the figure showing whether the main branch builds.
    static let statMainBuild = LocalizedStringResource(
        "engineering.stat.main_build",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing whether the main branch builds."
    )

    /// Name of the figure showing how many pull requests are open.
    static let statOpenPullRequests = LocalizedStringResource(
        "engineering.stat.open_pull_requests",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing how many pull requests are open."
    )

    /// Name of the figure showing how many tests fail at random.
    static let statFlakyTests = LocalizedStringResource(
        "engineering.stat.flaky_tests",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing how many tests fail at random."
    )

    /// Name of the figure showing how often it is deployed.
    static let statDeploys = LocalizedStringResource(
        "engineering.stat.deploys",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing how often it is deployed."
    )

    /// Name of the figure showing how many serious security weaknesses it has.
    static let statHighVulnerabilities = LocalizedStringResource(
        "engineering.stat.high_vulnerabilities",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the figure showing how many serious security weaknesses it has."
    )

    /// Under a failing build: when it started failing. %@ is a time such as '08:40'.
    static func noteFailingSince(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repository.note_failing_since",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under a failing build: when it started failing. %@ is a time such as '08:40'."
        )
    }

    /// Under the open pull requests: how many have waited past the 48-hour review target. %lld is the number.
    static func noteWaitingOverTarget(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repository.note_waiting_over_target",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the open pull requests: how many have waited past the 48-hour review target. %lld is the number."
        )
    }

    /// Under the flaky test count: it has gone up. %lld is the earlier count.
    static func noteFlakyUpFrom(_ a: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repository.note_flaky_up_from",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the flaky test count: it has gone up. %lld is the earlier count."
        )
    }

    /// Under the deploy rate: when it last deployed. %@ is a day and time such as 'yesterday 16:05'.
    static func noteLastDeploy(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repository.note_last_deploy",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the deploy rate: when it last deployed. %@ is a day and time such as 'yesterday 16:05'."
        )
    }

    /// Under the vulnerability count: how long is left to fix it. %@ is a length of time such as '2 days'.
    static func noteFixDue(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repository.note_fix_due",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Under the vulnerability count: how long is left to fix it. %@ is a length of time such as '2 days'."
        )
    }

    /// Heading of a repository's table of open pull requests.
    static let sectionPullRequests = LocalizedStringResource(
        "engineering.repository.section_pull_requests",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of a repository's table of open pull requests."
    )

    /// Beside the pull requests heading. The first %lld is how many are shown, the second how many are open.
    static func pullRequestsShown(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repository.pull_requests_shown",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Beside the pull requests heading. The first %lld is how many are shown, the second how many are open."
        )
    }

    /// Column heading: the title of a pull request.
    static let columnTitle = LocalizedStringResource(
        "engineering.column.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the title of a pull request."
    )

    /// Heading of a repository's table of recent builds.
    static let sectionBuilds = LocalizedStringResource(
        "engineering.repository.section_builds",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of a repository's table of recent builds."
    )

    /// Beside the recent builds heading: they are builds of the main branch.
    static let metaMainBranch = LocalizedStringResource(
        "engineering.repository.meta_main_branch",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside the recent builds heading: they are builds of the main branch."
    )

    /// Column heading: the message of a code change.
    static let columnCommit = LocalizedStringResource(
        "engineering.column.commit",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the message of a code change."
    )

    /// Column heading: whether a build passed.
    static let columnResult = LocalizedStringResource(
        "engineering.column.result",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: whether a build passed."
    )

    /// Column heading: when something happened.
    static let columnTime = LocalizedStringResource(
        "engineering.column.time",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: when something happened."
    )

    /// A finished build that passed.
    static let buildPassed = LocalizedStringResource(
        "engineering.build.passed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A finished build that passed."
    )

    /// A finished build that failed.
    static let buildFailed = LocalizedStringResource(
        "engineering.build.failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "A finished build that failed."
    )

    /// Shown in place of a time for something that happened yesterday.
    static let timeYesterday = LocalizedStringResource(
        "engineering.time.yesterday",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Shown in place of a time for something that happened yesterday."
    )

    /// Shown in place of a time for something that happened before yesterday. %@ is a short date.
    static func timeEarlier(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.time.earlier",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Shown in place of a time for something that happened before yesterday. %@ is a short date."
        )
    }

    /// Heading of a repository's table of tests that fail at random.
    static let sectionFlakyTests = LocalizedStringResource(
        "engineering.repository.section_flaky_tests",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of a repository's table of tests that fail at random."
    )

    /// Beside a heading: the list is sorted with the worst first.
    static let metaWorstFirst = LocalizedStringResource(
        "engineering.meta.worst_first",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside a heading: the list is sorted with the worst first."
    )

    /// Column heading: the name of an automated test.
    static let columnTest = LocalizedStringResource(
        "engineering.column.test",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: the name of an automated test."
    )

    /// Column heading: how often a test failed.
    static let columnFailed = LocalizedStringResource(
        "engineering.column.failed",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Column heading: how often a test failed."
    )

    /// How often a test failed. The first %lld is the failures, the second the runs.
    static func failedOfRuns(_ a: Int, _ b: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.repository.failed_of_runs",
            defaultValue: "\(a) \(b)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "How often a test failed. The first %lld is the failures, the second the runs."
        )
    }

    /// Heading of a repository's table of dependencies and ownership.
    static let sectionHealth = LocalizedStringResource(
        "engineering.repository.section_health",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading of a repository's table of dependencies and ownership."
    )

    /// Beside the health heading.
    static let metaDependenciesOwnership = LocalizedStringResource(
        "engineering.repository.meta_dependencies_ownership",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Beside the health heading."
    )

    /// A security fix is due. %@ is a length of time such as '2 days'.
    static func healthFixIn(_ a: String) -> LocalizedStringResource {
        LocalizedStringResource(
            "engineering.health.fix_in",
            defaultValue: "\(a)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "A security fix is due. %@ is a length of time such as '2 days'."
        )
    }

    /// Label of the row naming the people who know the code well.
    static let healthKnowledge = LocalizedStringResource(
        "engineering.health.knowledge",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Label of the row naming the people who know the code well."
    )

}
