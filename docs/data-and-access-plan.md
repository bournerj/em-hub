# EM Hub: how it works for real

A plan for replacing the sample data with real sources, real storage and real access control. It goes through each page, answers the questions raised, and ends with the build order and the decisions that need you.

Anything marked **(verify)** is from my knowledge of a vendor's product and should be checked against your plan, version or contract before we build on it. Nothing here has been tried against your accounts.

**Last checked against the app: 23 December 2026.** Paragraphs that start **Now:** say what the app does today. Everything else is still the plan.

---

## 1. Where things stand

You chose to run this as an experiment first: a local database, made-up accounts and made-up data, on a Mac that isn't your work one. The backend in section 3 is still the plan for real use. No outside system is connected, and the app makes no network calls.

### What is real and what is made up

| Part | Kept in the local database | Still made up |
|---|---|---|
| Sign-in | Five test accounts and who is signed in | The people. There is no password or single sign-on |
| My actions | Everything: add, complete, reopen | Each account's starting list |
| Today | Escalations, acknowledgement and replies | The items and the stat strip |
| Risks and decisions | Everything shown: level, mitigation steps, acknowledgement | The starting log |
| Goals | Everything shown, but it is read-only | The starting objectives |
| Finance | Daily cost history | The costs, budget, licences and drivers |
| Delivery | Weekly lead time per team | The figures, board, roadmap and dependencies |
| Service | Daily website downtime per team. Uptime and error budget are worked out from it | The figures, tickets and incidents |
| Engineering, Security, People | Nothing | Everything |

### Where the app doesn't follow this plan yet

These are harmless with made-up data. Each must be fixed before real data goes in.

1. **Most area pages aren't limited to the EM's team.** Today, My actions, People, Goals and Risks are. On Delivery only lead time is, and on Service only website uptime and error budget. Engineering, Security and Finance show every EM the same made-up data.
2. **The same figure can differ between pages.** Lead time on Delivery comes from the measurements table, but Today and Engineering each show their own made-up number. The same goes for spend on Today and Finance.
3. **A missing day of downtime counts as no downtime**, which makes uptime look better than we know it was. It should show as "no data".
4. **Nothing on screen says how old a figure is.** The time is stored with each measurement but not shown.
5. **Access rules run inside the app.** They are tested, but every account shares one unencrypted database file, so anyone who can open that file can read all of it.

### What the designs already assume

The sample app made some decisions for us without saying so. They are the seams this plan fits into.

- **Every screen reads through a repository protocol** (`TodayRepository`, `SecurityRollupRepository` and so on). Real data means writing another implementation of each protocol. The local database was added this way. Screens for loading data shouldn't need to change; new abilities, such as adding an action, need new use cases.
- **Domain models hold values, never text**, so they can come from a server as JSON without change.
- **The role decides what exists**, not just what is shown. The Head of Engineering rollups already use separate models with no names in them. The plan keeps that property all the way down to the server.
- **Escalations, replies and actions are the first records that originate in the app.** They now live in the local database, along with risks and goals.

---

## 2. Principles

1. **Don't replicate the source systems.** Keep only what the screens need: measurements, and thin references back to Jira, GitHub and the rest. A ticket's description, comments and history stay in Jira and open in Jira.
2. **Four kinds of data, four rules.** Everything the app touches falls into one of these. Decide which kind a thing is before deciding how to fetch it.

   | Kind | Examples | Rule |
   |---|---|---|
   | **Live** | SLA countdowns, open incidents, the detail of one ticket | Fetched or pushed when it matters, cached for minutes, never kept as history |
   | **Measurements** | Lead time per week, spend per service per day, open critical vulnerabilities per team | Computed once on ingest, stored forever, tiny |
   | **Reference** | Teams, people, repos, services and the links between them | Synced from the authoritative source, joined by one internal ID |
   | **App-owned** | Actions, escalations, goals, risks, 1:1 notes, growth plans, succession | The app is the system of record, so it needs backup, export and deletion |

3. **Each fact is computed once and stored once.** Duplication happens when two screens compute "lead time" separately. The Today stat, the Engineering figure and the Head's team table all read the same row.
4. **The server, not the app, decides who sees what.** A hidden column in the UI is not a control. The Head of Engineering's API should be unable to return a name.
5. **The app uses a service identity to read sources, then applies its own permission model.** It never holds a person's Jira or GitHub login.
6. **Every number says where it came from and when.** A stale figure with a timestamp is fine. A stale figure that looks live is a bug.

---

## 3. Where the data lives

### The options

| Option | What it is | Good | Bad |
|---|---|---|---|
| **A. Local only** | Each Mac holds a SQLite database and calls the sources directly | No server to run. Fastest to start. Nothing leaves the machine | The Head's rollup can't see the managers' data. Each EM re-fetches the same things. Four EMs mean four histories that disagree. Source tokens end up on laptops |
| **B. One backend for the organisation** | A small service with Postgres, scheduled ingestion, and an API. The Mac app is a client | One history. The rollup is a query. Tokens stay server-side. Web and iOS clients come for free. Access is enforced in one place | You run something. Needs hosting, backups, on-call |
| **C. B plus a local cache in the app** | As B, with a SQLite cache on the device | Instant launch and offline reading. | A second copy of the data to secure and expire |

### Recommendation

**B, then add C's cache.** The Head of Engineering rollup, the escalation path and the "personal data only for the EM" rule all need a shared, access-controlled store. Option A can't give any of the three.

**Now:** option A, on purpose, for the experiment. One SQLite file holds every test account, which is why the Head and the EMs can see each other's escalations. That only works because everyone "signs in" on the same Mac. It proves the screens and rules, not the sharing.

Your current module layout already supports this. Component modules stay as they are. Each gets a `Remote…Repository` that calls the backend, and the sample repositories stay for previews and tests. The app already has a `LocalStore` module that uses SQLite directly, with no extra library, and it can become the cache.

If you want to keep it small while learning: run the backend on one cheap container with one Postgres. The backend can be written in Swift (Hummingbird or Vapor) so the domain types are shared with the app, or in anything else behind an OpenAPI contract. I'd pick Swift for the learning exercise and OpenAPI so a web client isn't locked in.

### Moving off the local database

- **Throw the test data away; don't migrate it.** It is made up, and "Reset test data" already expects that. If you start keeping real actions or risks in it, tell me first, because it then needs an export.
- **The tables carry over.** `actions`, `escalations`, `escalation_messages`, `risks`, `decisions`, `company_objectives`, `team_objectives`, `key_results` and `measurements` are a first draft of the backend's tables. `accounts` and `session` don't carry over: the identity provider and org data replace them.
- **Teams and people are stored as names.** Replace them with internal IDs, or renaming a team will break its history.
- **Changes need a rule for clashes.** Two people can now change the same risk. Send the version that was read with each change, and refuse it if someone else changed the record first.
- **Changes need a safe retry.** The app should send an ID it made up with each new action or reply, so sending it twice adds it once.

### How big is this really?

Duplication and volume are smaller worries than they look, because we keep measurements, not records.

| Data | Rows per day | Per year |
|---|---|---|
| Per-service daily metrics (30 services × 10 measures) | 300 | ~110k |
| Per-team daily metrics (8 teams × 40 measures) | 320 | ~117k |
| Per-repo daily metrics (100 repos × 5 measures) | 500 | ~180k |
| Jira issue projection (updates, not whole issues) | ~200 | ~70k |
| Findings, tickets, incidents (current state, plus counts per day) | ~200 | ~70k |

That is under a million small rows a year, tens of megabytes. Postgres handles it without partitioning. The thing to avoid is storing raw events (every commit, every ticket comment, every cost line item). Keep those for 30 to 90 days at most, only if a metric needs them to be recomputed, and keep the daily aggregate forever.

### Avoiding duplication

- **One identity per thing.** A `person` row joins an HR ID, a GitHub login, a Jira account ID and an email. A `repo` row joins a GitHub ID, a service and a team. Ingest jobs upsert by `(source, external_id)`, so running one twice changes nothing.
- **Measurements are keyed `(metric, scope, period)`**, for example `lead_time / team:payments / 2026-W50`. Re-running a week overwrites it.
- **Screens never store figures.** They query the measurements table. Today's stat strip is a view over the same rows.
- **Every measurement records its definition version.** If we change how lead time is calculated, we can recompute history or mark the break instead of silently mixing definitions.
- **Days and weeks need one time zone.** The app uses the Mac's own. The backend should use one for the whole organisation, or two people in different places will get different days.
- **A gap is not a zero.** If a source was down, the period has no figure, and the chart shows a gap.

**Now:** the measurements table works this way, with three metrics: `cost.daily`, `lead_time.median_days` and `downtime.minutes`. Finance, Delivery and Service draw their history from it. Made-up figures fill any missing periods each time a page loads, standing in for the nightly job.

---

## 4. Page by page

### 4.1 My actions

**Now:** you can add, complete and reopen actions. Add works from the plus button on My actions and from the panels on Today, Delivery, Service, People and Risks. From a panel, the area is filled in and the action is due tomorrow. The last 20 completed actions show in a Done list, and older ones are kept but not shown. Each person sees only their own list.

Not built: editing or deleting an action, a link back to where it came from, actions from another person, and recurring ones.

**What happens to completed actions?**

- Ticking one sets `completedAt` and moves it to a Done group. The group shows the 20 most recent, and reopening one is the undo. (The first version of this plan said 14 days and an Undo toast. A count is simpler, and the list never goes empty after a holiday.)
- Older ones drop out of the screen but are **kept**, not deleted. Completed actions are the raw material for 1:1 prep, review write-ups and "what did I get done this quarter". Nothing is lost, and there is no reason to delete rows this small.
- Completing an action that was created from something else (a risk, a goal, an escalation) does not complete that thing. It only records that the commitment was met. The reverse is optional: completing the risk's mitigation can offer to tick the linked action.
- Reopening is allowed and clears `completedAt`. The action keeps its original due date, so it may come back late.
- **An action can hold personal information**, because the EM types what they like: "Write Leo's probation review". Treat every action as private to its owner. The Head's API must never return an EM's actions, not even a count by area.
- **Leavers:** actions about a person follow the same retention rule as their 1:1 notes, which needs the link to the person that `source` gives.

**Where do actions come from?**

Actions are **app-owned**. They are the EM's own commitments, not a mirror of any tracker. There are four ways to create one:

1. **Typed in** on the screen.
2. **Created from something in the app.** "Add to my actions" on a Today item, a risk's mitigation step, a goal's next step, or something agreed in an escalation thread. The action keeps a `source` reference (`type`, `id`) so it links back. **Now:** only the area is kept, or "escalation". Add the ID before real use, because it can't be worked out afterwards. It would also let a person's record list the actions about them; today that list is separate made-up data.
3. **Assigned by another person.** The Head of Engineering can give an EM an action. It arrives with the assigner's name and appears under "From others". This is the one place two people write to the same record, so it needs an `assignedBy` and a notification.
4. **Recurring.** A weekly review or monthly 1:1 round. Completing one creates the next. Keep this for later.

What we deliberately don't do: import every Jira ticket assigned to the EM. That would rebuild Jira's inbox. An action can hold a link to a ticket instead.

Fields: `id`, `owner`, `title`, `due`, `area`, `source`, `assignedBy`, `createdAt`, `completedAt`. Built so far: `id`, `owner`, `title`, `due`, `area`, `completedAt`. `archivedAt` is no longer needed, as nothing is archived.

---

### 4.2 Engineering

**What would the app connect to?**

| Measure | Source | How |
|---|---|---|
| Repos | GitHub | Organisation API, plus repository webhooks (created, archived, transferred) |
| Pull request flow (review time, size, throughput) | GitHub | PR and review APIs. Backfill from history on connect, then incremental |
| Deployment frequency | CI/CD | GitHub Deployments or Actions if you deploy from there. Otherwise the deploy tool's API (Argo CD, Octopus, Spinnaker and the like). This depends on your stack |
| Lead time for changes | GitHub, and the deploy source | First commit (or PR open) to production deploy, matched by commit SHA |
| Change failure rate | Deploy source and incident tool | A deploy followed by an incident, rollback or hotfix within a window. You have to define "failure", and we should write that definition down |
| Recovery time | Incident tool (PagerDuty, Opsgenie, incident.io, or Jira) | Incident open to resolved |
| DXI | DX | See below |
| Tech debt and end of life | GitHub dependency data, endoflife.date | See below |
| People and teams | HR system and identity provider | See "How will the engineers be kept up to date" |

**Trends: where does the history live?**

In the backend's Postgres, as weekly and daily measurements (section 3). This is the part snapshots can't give you, and it is cheap:

- The app asks for `metric`, `scope`, `from`, `to`, `grain` and gets a small array. A 12-month weekly chart for a team is 52 numbers.
- Backfill on first connection gives you history on day one for the metrics the sources keep: GitHub PRs go back years, but Actions logs and some deploy history expire (Actions keeps 90 days by default), so deploy-based metrics may only start from when we connect. Be ready for that.
- Because the measurement definition is versioned, a changed definition doesn't corrupt the trend.
- The Mac app caches the series it last showed, so charts draw immediately and refresh behind.
- A local database only makes sense inside a single-user tool. For anything the Head of Engineering rolls up, the server holds it.

**How will the list of repos be kept up to date? By GitHub team?**

Not by team alone. A GitHub team's access to a repo is a permission, not ownership: many teams have read access to many repos. In order of preference:

1. **A repository custom property** such as `team` or `service`, set in the GitHub organisation. It is explicit, lives with the repo, and can be required at creation **(verify: availability on your plan)**.
2. **A service catalogue** (Backstage, OpsLevel, Cortex) if you have one, as the source of repo-to-service-to-team.
3. **CODEOWNERS** as a cross-check.
4. GitHub team with admin or maintain permission as the fallback.

Sync is a nightly full list plus webhooks for create, archive and transfer. Anything with no owner appears in an **Unowned repos** list. That list is a feature, not an error: it is how the data stays clean. Archived repos are kept for history but excluded from counts.

**How will the engineers be kept up to date?**

The HR system (or the identity provider's directory, if HR is not available) is the source of truth for who exists, their team, manager, start date and leaving date. GitHub is a cross-check, not the source.

- Daily sync from HR or the directory, reading only the fields we need.
- Link to GitHub by the SSO identity (organisation SAML or SCIM mapping) or work email **(verify)**, not by name.
- A joiner or leaver shows up as a diff between syncs. The EM sees a prompt ("Priya has left; reassign her repos and actions"), and the leaver's personal records follow the retention rule.
- Specialisms, growth plans and succession are app-owned and entered by the EM. They are never overwritten by sync.

**How will system and tech-stack dependencies be read and kept up to date?**

- **Detection:** weekly job per repo using GitHub's dependency graph and SBOM export **(verify)**, plus parsing runtime markers (`engines` in package.json, `.tool-versions`, Dockerfile `FROM`, Gradle and Podfile versions). Store the current components and versions per repo, and when they changed. Don't store file contents.
- **End-of-life dates:** the public endoflife.date API gives release and support-end dates for common runtimes and frameworks. Match detected versions to those dates. For internal or niche components, an EM enters the date by hand.
- **The "Tech debt and end of life" table** is then: detected component, repo, team, and the end-of-life date. "Before migration ends" is an EM-entered deadline tied to a plan, because that is a decision, not a fact.
- **Dependabot alerts** feed Security, not this table, to keep the two screens from showing the same thing twice.

**How will the app access DXI data?**

DXI is DX's index. DX offers a web API and bulk data export **(verify that your plan includes API access)**. The backend pulls the quarterly team and organisation scores on a schedule. If API access isn't included, the fallback is a manual CSV upload each quarter, which is workable because the survey is quarterly.

One rule matters more than the plumbing: **respect DX's anonymity thresholds.** If a team has fewer than the minimum respondents, DX won't give a team score, and the app must not try to work one out by subtracting scores. Show "not enough responses".

**How will it measure impact?**

This is the hardest one, and I'd be honest about it on screen. Output measures (deploys, lead time) aren't impact. What we can measure reasonably:

- **Investment balance.** What share of completed work was new capability, maintenance, tech debt, support. It comes from Jira issue type, label or epic category, set up once. This is what the current "new capability work" figure should mean.
- **Goal progress.** Engineering work linked (epic to goal) to the goals on the Goals screen, with key result values entered or pulled from a product analytics tool.
- **Outcome metrics** such as adoption or revenue are not in these systems. Link out to the dashboard that owns them rather than copy the number.

What I'd drop: **"Diffs per engineer."** It's in the design and now in the app as a team figure, but a per-engineer rate invites ranking, which the product rules forbid, and it is easy to game. If we keep any version of it, it should be a team throughput trend with no per-person breakdown.

---

### 4.3 Delivery

**Now:** lead time shows the last 12 whole weeks for the EM's own team, and one line per team, in alphabetical order, for the Head. Both read the same rows. It is defined as the median days from first commit to running in production, for work that reached production that week (definition version 1). The real source is GitHub and the deploy tool, not Jira, so this comes with Engineering in the build order.

**Best way to get and store the Jira data?**

A daily full download is the wrong shape. Do this instead:

- **Incremental sync.** On connect, backfill the last 6 to 12 months of issues for the mapped projects. After that, receive Jira webhooks for issue and sprint events and, as a safety net, run `updated >= -1d` every 15 minutes or so. This keeps the stored projection current without re-reading everything.
- **Store a projection, not the issue.** Issue key, type, status category, team, sprint, story points, epic, labels, flagged or blocked, assignee ID, and **the timestamps of each status change**. No descriptions, comments or attachments.
- **Volume** is small: eight teams at a few hundred issue updates a month is a few thousand rows a month, plus transitions.
- **Live fetch** is right for one thing only: opening an item. The panel fetches that issue from Jira at that moment, so the detail is always current and we store nothing extra.
- **Live fetch for the whole screen is a bad idea**, as you suspected. Several JQL queries per team, paged 100 at a time, with rate limits and 1 to 3 second responses, makes the screen slow and fragile. Computing from the stored projection is instant.

**What is valuable here, without rebuilding Jira?**

Jira already shows the board and backlog. This screen should answer questions Jira makes you work to answer:

- **Is the sprint going to land?** Committed versus done, scope added mid-sprint, carry-over from the last sprint, and a burn-up with a projected finish.
- **What is stuck?** Items blocked or flagged, and **aging work in progress**: anything sitting in a status much longer than the team's usual.
- **Flow, not velocity.** Cycle-time distribution (the median and the 85th percentile), work in progress per person, throughput trend. For kanban teams this replaces sprint figures.
- **Cross-team dependencies.** Unresolved "is blocked by" links that cross a project boundary, with age. This is the table the Head of Engineering needs and Jira has no view for it.
- **The roadmap.** Epics with start and target dates (or Jira Plans, if you use it **(verify)**), with a forecast finish from throughput and a "2 weeks late" marker when the forecast passes the target. We show epics, not tickets.
- **Release readiness.** What is left on the next fix version, linked to Service if open bugs block it.

Everything on the screen links out to Jira for editing. The app is read-only for Jira.

---

### 4.4 Service

**Now:** website uptime for the last 30 days comes from minutes of downtime per day, per team. The error budget is worked out from the same minutes, so the two can't disagree. The monitoring tool therefore needs to give us **downtime minutes per day**, not just a monthly percentage. A website shared by several teams also needs a rule for whose downtime it is.

**Crash-free rate without wrestling Firebase**

Firebase's crash-free figures aren't offered through a simple API, so there are three routes:

1. **Firebase to BigQuery export.** Crashlytics can export crash data to BigQuery, and Analytics can export sessions. A scheduled query computes crash-free users (and sessions where available) per app and version, and the backend reads the result. Free to set up, but you maintain the query. Crashlytics exports crashes, not total sessions, so the denominator comes from the Analytics export **(verify)**.
2. **The stores' own numbers.** Google Play's Reporting API exposes crash and ANR rates, and App Store Connect has crash metrics **(verify both)**. This is the rate the stores see and rank on, with no instrumentation to maintain.
3. **A different tool.** Sentry and Bugsnag publish crash-free sessions as a first-class number through an API. If crash reporting is changing anyway, this is the lowest effort.

I'd start with route 2 for the headline figure (it needs no code in your apps) and add route 1 only if you need per-version or per-team detail.

**API response times and uptime** come from whatever monitors them: Datadog, New Relic, Grafana, CloudWatch or a synthetic monitoring service. Read the **computed SLO or SLI** through its query API, not raw traces, so we store one number per service per day.

**Ticket data: live fetch?**

The need is right, but "live" isn't quite the answer. Polling the help desk from every Mac is slow and wasteful. Make it event-driven:

- The backend receives help desk **webhooks** (Jira Service Management, Zendesk, Freshdesk, whichever you use) and keeps a small projection: ticket, priority, team, opened, and **`breachAt`**, the moment the SLA runs out. JSM exposes SLA timers through its API **(verify)**.
- The app **counts down from `breachAt` on the device**, so the screen is accurate to the second without polling.
- A reconcile job every 5 minutes catches missed webhooks, and fixes business-hours calendars and paused clocks, which are where SLA maths goes wrong.
- A background check **notifies** at thresholds ("breaches in 1 hour") so overdue doesn't depend on someone having the app open.
- Opening a ticket fetches its detail live.

**Incidents** come from the incident tool (PagerDuty, Opsgenie, incident.io), with the review actions tracked in Jira.

---

### 4.5 Security

**Go direct to the security platform, or rely on Jira tickets?**

**Go direct, and use Jira only for who is fixing it.**

- Tickets are a lagging, lossy copy. Not every finding becomes a ticket, a ticket can be closed without the fix landing, and one ticket can cover many findings. Counting tickets would under-report.
- The platform (Snyk, GitHub Advanced Security and Dependabot, Wiz, Semgrep, or whatever you run) is the truth for **what exists**: severity, first seen, fix available, status.
- Jira is the truth for **who is working on it**: ownership and progress. Store the ticket key against the finding when one exists.
- The **fix-by policy** (for example critical in 7 days, high in 30) is configuration in the app. "Past fix date" is computed, so changing the policy updates the history sensibly.
- Store findings as a current-state table plus a **daily count per team and severity**, which is what feeds the trend lines.
- **Certificates** come from a certificate monitor or the cloud provider (AWS ACM, cert-manager), plus a manual register for ones nothing sees.
- **Audits and pen tests** are entered by hand: app-owned, with dates and owners.

If you only run GitHub's security tools, one integration covers it. If there is a separate platform, start with that, since it usually covers more than the repos.

---

### 4.6 Finance

**Now:** the cost trend shows six months, and compares this month so far with the same days last month. It reads daily totals. Cost is kept in total and per service, not per team. Connecting for real therefore needs at least six months of daily history on day one.

**How will the app know what services cost?**

Your cloud bill, not the public price list. The distinction matters for your negotiated rates:

- **AWS Cost Explorer API** (`GetCostAndUsage`) gives daily cost grouped by service, account or tag. It costs a small amount per request, so the backend calls it once a day and stores the result, never from each app.
- **Cost and Usage Report (Data Exports)** to S3 is the detailed source. It carries **your actual costs**, including discounts, savings plans, reservations and credits, and gives you net figures **(verify how your enterprise discount appears in your report)**. The public price list gives list prices only, and I wouldn't use it. Your trend should come from billing data, which already reflects your negotiated price.
- **Cost Anomaly Detection** has an API that returns spikes **(verify)**. I'd compute spikes ourselves (today against the trailing 28-day average per service) so the rule is visible and the same across clouds. It's the same method the sample uses.
- **Forecast:** month-to-date plus a run-rate projection that we calculate, so it's explainable. The "£146,900 against £140,000" figure should be traceable to a formula.
- **Attribution to teams is the real work.** Cost only splits by team if resources carry **cost-allocation tags** (`team`, `service`) that are activated in billing. Untagged spend shows as **Unallocated**, with its share, and that share is the data-quality score for finance. Shared costs (networking, platform) need an allocation rule you choose.
- **Other cloud and tools:** GCP billing export to BigQuery, Datadog's usage API, and a **hand-kept register** for licences and SaaS (supplier, annual cost, renewal date), which is what the Today "licence renews" item reads.

Store daily cost per service and per team, tagged with the source and the tag coverage at the time.

---

### 4.7 People

**Now:** all made up, and nothing about people is stored. An EM can open only their own team's records. The Head's People page has no names, and gives the capacity figure with no reason. 1:1 notes, growth plans and succession can be read but not edited, so the forms for them still need designing.

**Where would people data be held?**

This is the most sensitive data in the app, so it gets stricter handling than the rest.

| Data | System of record | In EM Hub |
|---|---|---|
| Who works here, team, manager, dates | HR system | Synced read-only, minimal fields |
| Open roles, pipeline, offers | Recruiting system (Greenhouse, Ashby, Lever) | **Counts only**, no candidate names |
| Leave | HR system | Synced daily, with the leave **type**, not the reason |
| Growth plans, 1:1 notes, review notes, specialisms | **EM Hub** | App-owned, EM-only |
| Succession (who could cover whom) | **EM Hub** | App-owned, EM-only |
| Succession **gaps** | Computed | The only form the Head of Engineering gets |

How it is protected:

- **Separate tables, separate policy.** Personal data lives in its own schema with its own access rules. A bug in a measurements endpoint can't leak it.
- **The Head's API can't return a name.** The rollup endpoints read a **view** that holds counts and flags only (`team`, `size`, `open_roles`, `has_succession_gap`). The names never reach those code paths, and a contract test asserts it.
- **Encrypted at rest**, and consider extra application-level encryption for notes so a database dump doesn't expose them.
- **Audit log** of who opened which person's record.
- **Retention and rights.** Decide, with HR, how long a leaver's notes are kept and how a subject access request is answered. This is UK-style personal data about employees. It needs a lawful basis and an owner, and I'd involve your data protection contact before building it, not after.
- **Leave reasons** should not come from HR unless the person has agreed. Showing leave type and dates to the EM is enough for planning. The Head gets a capacity figure with no reason at all.

**How could calendar data be updated?**

Two different needs, two different sources:

- **Team availability** (who is in today, who is away next week) comes from the **HR leave records**, because they are authoritative, include approvals, and need no calendar permissions. Sync daily and again each morning.
- **The EM's own calendar** (next 1:1, whether the 1:1 cadence is slipping) can be read **on the device with EventKit**, which already holds their Google or Microsoft accounts. This needs no company-wide admin consent and the data never goes to the server. Only the answer ("last 1:1 with Priya: 3 weeks ago") is shown, and only to that EM.
- If you want calendar-derived out-of-office for the whole team, Microsoft Graph free/busy (`getSchedule`) or Google's free/busy exist **(verify)**, but they need admin consent and give presence without reasons. I'd skip them while HR leave covers it.

---

### 4.8 Today

Today is not a source. It is a **view over the other pages**, plus app-owned state.

- Each area publishes **attention items** (an SLA about to breach, a certificate expiring, a blocked ticket, a spend spike) as rules over its own data. The rules are code, small and testable. Today reads the combined list.
- Items get a stable ID `(area, rule, subject)` so "I've dealt with this" and "snooze" survive refresh.
- Escalating, acknowledging and replying are app-owned (section 6).
- The stat strip reads the same measurements as the area screens, so the figures can't disagree.

**Now:** each EM has their own team's items, and the sidebar count matches the page. The items are made up, not yet worked out from the other pages.

**Assign and Snooze** are in the designs but not built, and need decisions:

- **Snooze** is app-owned: `(user, itemId, until)`. It hides the item for that person only, and never from the Head if it was escalated. An SLA or certificate item should come back early if it gets worse.
- **Assign** would change who owns a ticket or pull request. This plan is read-only towards Jira and GitHub, so there are three choices: open the item in the source system to assign it there, record a "looking at it" name only in EM Hub, or let the backend write to the source. I'd start with the first. The third needs write access, and changes made by a service account hide who really did it.

---

### 4.9 Goals and Risks

Both are **app-owned**. The only external links are:

- Goals: epics or work linked to a goal, and key result values entered by hand or pulled from an analytics tool.
- Risks: links to incidents, vulnerabilities and tickets.

**Now:** both are in the local database.

- **Goals** are read-only. An EM sees their team's objectives and the Head sees every team's.
- **Risks:** an EM can change the level and add mitigation steps on any risk that affects their team, including one shared with another team. The Head sees only risks marked shared or escalated, and can acknowledge them.
- **Not built:** adding or closing a risk, changing who it is shared with, moving its review date, recording a decision, and editing goals or key results.

Three rules to add with the backend:

- **Keep a history of changes**: who changed the level, when, and from what. At the moment only the latest value is kept.
- **Sharing is a deliberate step.** Making a risk visible to the Head should show the EM exactly what the Head will see, including the owner's name and every mitigation step.
- **An escalated risk and an escalated Today item are separate things** in the app. Decide whether escalating a risk should start a conversation on the Head's Today, as an item does. I'd say yes, using the same escalation record.

Risks that name people or involve HR matters should carry the same sensitivity flag as People data (section 6), so the Head sees only the shared ones.

---

### 4.10 Search, filters and iPhone

**Search** and the team and time filters are drawn in the designs but aren't in the app.

- Search runs **on the server, under the same access rules as the pages**. A result the person couldn't open must not appear, and neither should a count that hints at it.
- Personal notes stay out of the search index. An EM can search their own team's people by name, and the Head can't search for people at all.
- The team filter only offers teams the person may already see. It is a convenience, not a control.

**iPhone** is designed in Paper and not built. It uses the same backend and sign-in, with some extra rules:

- **Notifications show no personal details.** A lock screen can be read by anyone nearby, so "A review is due", not "Leo's probation review is due".
- **No personal data is kept on the phone**, the same as on the Mac.
- **Actions and replies made offline** are either queued with a clear "not sent yet", or refused. I'd refuse at first, as the designs already have a "couldn't save" state.
- Hide the screen's contents in the app switcher, and consider asking for Face ID.

---

## 5. Access: signing in and roles

**Now:** you pick one of five made-up accounts: four EMs, one per team, and the Head of Engineering they report to. The choice is remembered until you switch account. Signing in as someone else rebuilds everything, so nothing is left over from the last person. Each role is limited in the use cases, not only in the screens, and tests check what each role can load.

**How do I sign in?**

Single sign-on with the company identity provider (Okta, Entra ID or Google Workspace), using **OpenID Connect with Authorization Code and PKCE**. On macOS the app opens the system web authentication session, gets the code, and exchanges it. Tokens go in the **Keychain**. There are no passwords in EM Hub, and multi-factor authentication and device rules are whatever the identity provider already enforces.

- The backend validates the token on every request and issues its own short-lived session token with refresh.
- A web or iOS client later uses the same flow, so nothing is Mac-specific.
- Sign-out clears the Keychain items and the local cache. If the cache holds personal data, it should be encrypted and wiped on sign-out. The simplest rule is to **never cache personal data** on the device.

**How do I tell an EM from the Head of Engineering?**

Not with a role stored in the app. **Derive it from the organisation**, and let the server resolve it:

- The HR system or directory says who manages whom. A person who manages engineers is an EM for those teams. A person whose reports are EMs is a Head of Engineering for that group.
- An identity provider group (`em-hub-user`) says who may use the app at all. It's the on/off switch.
- The server turns that into the viewer the app already models: `engineeringManager(teams:)` or `headOfEngineering(teams:)`. The app trusts this response and never lets the user choose.

Two refinements the sample doesn't have yet:

- **An EM can manage several teams**, so `engineeringManager(team:)` should carry a list.
- **Treat roles as permissions, not types.** "Can see personal data for team X" and "can see rollups for teams A to D" are separate grants. Someone who is acting EM for one team and Head for the rest then works without a special case. The role names become labels over those grants.

**Remove before anyone real uses it:** the account picker, the made-up accounts and the "Reset test data" button. All three are in every build at the moment. (The old `EMHUB_VIEWER` switch has gone. `EMHUB_DATABASE`, which gives the UI tests a temporary database, is already ignored in release builds.)

**RBAC for source data**

The backend reads sources with its own read-only service accounts (a GitHub App, a Jira API user, a read-only cloud role). That means the app can see more than any one EM could in the source tools, so the app must **restrict by team mapping**: an EM only receives data for their teams' projects, repos and services. Keep the service accounts narrow, and don't point them at projects that aren't mapped to a team.

**Who can do what**

| | EM, own team | EM, other teams | Head of Engineering |
|---|---|---|---|
| Today items | See, escalate, reply | Nothing | Only those escalated to them, plus incidents and thresholds |
| Actions | Own list only | Nothing | Own list only |
| Area figures | See | Nothing | Per team, alphabetical, never ranked |
| People, 1:1s, growth plans, reviews | See and edit | Nothing | Nothing. Headcount, capacity and succession gaps by team only |
| Goals | See and edit | Nothing | See every team's |
| Risks | See and edit | Only risks that also affect their team | See shared and escalated ones, acknowledge |
| Decisions | See and add | Those that apply to every team | See shared ones |

"Edit" for people and goals, and "add" for decisions, aren't built yet.

**When someone's role changes:** an EM who moves team loses access to the old team's personal records the same day, and the new EM gains the team's figures at once. Whether they also inherit the old EM's 1:1 notes is a decision for HR (section 9).

---

## 6. Escalation: the data flow

An escalation is an **app-owned record**, created and read through the backend.

**Now:** the whole loop works in the local database. An EM escalates an item with an optional note, and it appears on the Today page of the person they report to. The Head acknowledges or replies, the EM sees that and can reply back. A reply from the Head also counts as acknowledging.

Personal items can't be escalated. The panel says so in place of the note box and the Escalate button, and the use case refuses them too. Anything in the People area counts as personal unless it is marked otherwise, so an item nobody has classified stays with the EM. The app can't check what an EM types in the note on any other item.

Missing, compared with the plan below:

- **Resolving.** An escalation never closes, so it stays on both lists for good, and the same item can't be escalated a second time.
- When it was acknowledged, and by whom. Only a yes or no is kept.
- The facts from the item. Only the title, and the note or summary, are sent.
- Notifications. The other person sees it the next time their page loads.
- What happens when the EM reports to nobody. The app sends it to an empty recipient; the server should refuse it.

```
EM on Today ──escalate(itemRef, note)──▶ backend
                                          │ 1. Resolve the EM, their teams and their manager from the org data
                                          │ 2. Check the item is theirs and is not personal
                                          │ 3. Build the shared snapshot on the server (title, area, teams, chosen facts)
                                          │ 4. Store escalation + first message
                                          │ 5. Notify the recipient (push, email or chat message)
                                          ▼
Head on Today ◀── "Needs you" list ◀── escalations where recipient = me
        │
        ├─ acknowledge ─▶ status, time, who ──▶ visible to the EM
        └─ reply ───────▶ thread message ─────▶ visible to the EM
```

**Record:** `escalation(id, itemRef, snapshot, fromUser, toUser, teams, status, createdAt, acknowledgedAt, resolvedAt)` and `message(id, escalationId, author, text, createdAt)`.

**Rules that keep it safe:**

- **The recipient is the escalating EM's manager**, taken from the org data, not typed by the user. An EM can't escalate to an arbitrary person.
- **The server builds the snapshot.** The client sends an item reference and a note, not the content. That stops a client putting extra personal detail into what the Head sees.
- **Personal items can't be escalated as they are.** A probation review, a performance concern or a leave reason has a `sensitivity: personal` flag, and the server refuses it, or sends only a redacted summary the EM approves. The note is free text and can't be checked reliably, so the form should remind the EM that the Head will read it. This protects the product rule that the Head sees no personal data.
- **Visibility** is the author, the recipient, and nobody else by default. A delegate or deputy is an explicit grant with an end date.
- **The thread is append-only.** Messages are not edited or deleted, only added. Corrections are new messages. Resolving closes the thread.
- **Audit:** creation, acknowledgement, replies and reads are logged.
- **Resolving:** either person can do it. It leaves both Today pages, stays readable from the item, and the item can be escalated again as a new record.
- **Status** is `open`, `acknowledged`, `resolved`, so the EM sees movement without chasing. Add an expected reply time later if escalations go quiet.
- **Retention:** keep for as long as the decision matters (suggest two years), then archive. It may include sensitive business context.

Enforcement is in the database as well as the API: Postgres row-level security keyed on the authenticated user means a missing check in one endpoint isn't a leak. A separate policy engine (OPA, Cerbos) is the alternative if the rules grow.

---

## 7. Cross-cutting

- **Freshness:** each measurement carries `asOf`. The UI shows it ("updated 6 minutes ago") and marks a figure stale after a threshold. A source being down shows a stale banner on that figure, not a failed screen.
- **Data quality is a feature.** Unowned repos, unallocated spend, people with no GitHub link, issues with no team: each is a list the EM can fix. They're also the best test that the integrations are right.
- **Rate limits and backoff** live in the connectors, not the app. The Mac app calls one API.
- **Secrets:** source tokens sit in the backend's secret store, rotated, read-only, and never reach a device.
- **Backups and export:** app-owned data (actions, goals, risks, notes, escalations) is the only data that can't be re-fetched, so it is the only data that needs real backups and an export.
- **Observability:** each connector reports last success, rows changed and errors, and the app has a small Sources screen so the EM can see why a figure looks wrong.
- **Testing:** the repository protocols stay, so the app tests keep running against doubles. Add contract tests for the backend API, and one that proves the Head's endpoints never return a name.
  **Now:** every line of the app and its modules is covered, and mutation tests check that the tests notice when behaviour changes. Hold the backend to the same standard, above all for its access rules.
- **Encryption on the device:** the local database isn't encrypted by the app. Before it caches anything real, encrypt it or rely on FileVault as a stated requirement, and keep personal data out of it either way.
- **Failures:** if the database file can't be opened, the app quietly uses a temporary one and forgets everything when it quits. That's fine for a test. With real records it must say so.
- **Cost:** a small container, a managed Postgres, a scheduler, and the API calls above (Cost Explorer being the only one that charges per request). Small, but not zero.

---

## 8. Build order

The aim is to prove each connector against the real thing before building more screens on it.

**Done, on made-up data:** every Mac page for both roles, test accounts, actions, escalations and replies, risk editing, goals storage, and measurement history for cost, lead time and uptime. The iPhone app is designed.

**Next, while it is still an experiment.** None of these need a backend or a real account:

1. Resolve an escalation, and record when it was acknowledged.
2. Keep the `source` ID on actions, and allow editing and deleting them.
3. Add and share risks, record decisions, and edit goals.
4. Limit every area page to the EM's team, and make Today and Engineering read the shared measurements.
5. Show how old each figure is, and show gaps as gaps.

**Then, for real use:**

1. **Foundations.** Backend skeleton with sign-in, the viewer resolved from the org data, the Postgres schema for reference data and measurements, and the first `Remote…Repository` behind the existing protocols. Remove the account picker, the made-up accounts and the reset button.
2. **App-owned records.** Actions, escalations, replies, risks, decisions and goals move from the local database to the backend. These need no external source, and they make the Head and EM views really talk to each other.
3. **Reference data.** HR sync for people and teams, and GitHub sync for repos with the owner property. Show the unowned lists.
4. **Engineering.** GitHub PR and deploy measurements with backfill, then DXI. Real lead time replaces the made-up series here, which also feeds Delivery and Today.
5. **Service.** Help desk webhooks with SLA countdown, then the monitoring SLOs, then crash-free from the stores.
6. **Delivery.** Jira projection and webhooks, then sprint, flow and dependency views, then the roadmap.
7. **Security.** The platform integration, the fix-by policy, certificates.
8. **Finance.** Billing data, tag coverage, anomalies, forecast.
9. **People.** HR leave and the recruiting counts, then EventKit for the EM's own calendar. Last, because it needs the legal conversation first.
10. **Notifications and the cache.** Push for thresholds and replies, and a local cache for fast launch.
11. **iPhone.** It needs the backend, sign-in and notifications first.

Order by risk would also put a **single thin vertical slice first**: one real metric (say, pull request review time from GitHub) from connector to chart, to prove the architecture before the rest.

---

## 9. Decisions

### Made

- **Local first, as an experiment.** A local database and made-up accounts for now. The backend is still my recommendation for real use.
- **It's for you, for now,** to prove the idea before you take it to work. If others will use it, sign-in, team mapping and access control are not optional.
- **The Head of Engineering sees succession gaps by team only,** with no names.
- **Each EM looks after one team in the app.** Several teams per EM is still in the plan (section 5) and not built.

### Needed soon, for the experiment

1. **Do you want to drop "Diffs per engineer"?** I'd drop it.
2. **What should Assign do?** I'd open the item in its source system (section 4.8).
3. **Should escalating a risk start a conversation on the Head's Today?** I'd say yes (section 4.9).

### Needed before real data

4. **Where would the backend be hosted, and who runs it?** Your company's cloud, or a personal one? This changes how sign-in and personal data have to work.
5. **Which systems do you actually use?** For each: help desk, incident tool, security platform, monitoring, HR system, recruiting system, CI/CD, identity provider. The plan above names options. I need the real ones.
6. **Is personal data about your team allowed in a tool like this?** Check with HR or data protection before any real 1:1 note, review or probation item goes in. That includes typing one into the test version.
7. **When an EM changes, who gets the old EM's 1:1 notes?** The new EM, HR, or nobody?
8. **How do you define "change failure" and "impact"?**
9. **How are repos, services and teams tagged today?** Cost, uptime and repo ownership all depend on it.
