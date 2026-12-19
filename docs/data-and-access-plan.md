# EM Hub: how it works for real

A plan for replacing the sample data with real sources, real storage and real access control. It goes through each page, answers the questions raised, and ends with the build order and the decisions that need you.

Anything marked **(verify)** is from my knowledge of a vendor's product and should be checked against your plan, version or contract before we build on it. Nothing here has been tried against your accounts.

---

## 1. What the designs already assume

The sample app made some decisions for us without saying so. They are the seams this plan fits into.

- **Every screen reads through a repository protocol** (`TodayRepository`, `SecurityRollupRepository` and so on). Real data means writing a second implementation of each protocol. No view, view model or use case changes.
- **Domain models hold values, never text**, so they can come from a server as JSON without change.
- **The role decides what exists**, not just what is shown. The Head of Engineering rollups already use separate models with no names in them. The plan keeps that property all the way down to the server.
- **Escalations, replies and actions are the first records that originate in the app.** The `escalations.json` file is a stand-in for a real table.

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

Your current module layout already supports this. Component modules stay as they are. Each gets a `Remote…Repository` that calls the backend, and the sample repositories stay for previews and tests. A `Cache` module (SQLite via GRDB or SwiftData) sits behind the repositories.

If you want to keep it small while learning: run the backend on one cheap container with one Postgres. The backend can be written in Swift (Hummingbird or Vapor) so the domain types are shared with the app, or in anything else behind an OpenAPI contract. I'd pick Swift for the learning exercise and OpenAPI so a web client isn't locked in.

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

---

## 4. Page by page

### 4.1 My actions

**What happens to completed actions?**

- Ticking one sets `completedAt` and moves it to a Done group. It stays visible there for 14 days, with an Undo toast for the first few seconds.
- After 14 days it drops out of the screen but is **kept**, not deleted. Completed actions are the raw material for 1:1 prep, review write-ups and "what did I get done this quarter". Nothing is lost, and there is no reason to delete rows this small.
- Completing an action that was created from something else (a risk, a goal, an escalation) does not complete that thing. It only records that the commitment was met. The reverse is optional: completing the risk's mitigation can offer to tick the linked action.
- Reopening is allowed and clears `completedAt`.

**Where do actions come from?**

Actions are **app-owned**. They are the EM's own commitments, not a mirror of any tracker. There are four ways to create one:

1. **Typed in** on the screen.
2. **Created from something in the app.** "Add to my actions" on a Today item, a risk's mitigation step, a goal's next step, or something agreed in an escalation thread. The action keeps a `source` reference (`type`, `id`) so it links back.
3. **Assigned by another person.** The Head of Engineering can give an EM an action. It arrives with the assigner's name and appears under "From others". This is the one place two people write to the same record, so it needs an `assignedBy` and a notification.
4. **Recurring.** A weekly review or monthly 1:1 round. Completing one creates the next. Keep this for later.

What we deliberately don't do: import every Jira ticket assigned to the EM. That would rebuild Jira's inbox. An action can hold a link to a ticket instead.

Fields: `id`, `owner`, `title`, `due`, `area`, `source`, `assignedBy`, `createdAt`, `completedAt`, `archivedAt`.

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

What I'd drop: **"Diffs per engineer."** It's in the design as a team figure, but a per-engineer rate invites ranking, which the product rules forbid, and it is easy to game. If we keep any version of it, it should be a team throughput trend with no per-person breakdown.

---

### 4.3 Delivery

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
- **Leave reasons** (the sample shows "Christmas leave") should not come from HR unless the person has agreed. Showing leave type and dates is enough for planning.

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

---

### 4.9 Goals and Risks

Both are **app-owned**. The only external links are:

- Goals: epics or work linked to a goal, and key result values entered by hand or pulled from an analytics tool.
- Risks: links to incidents, vulnerabilities and tickets.

Risks that name people or involve HR matters should carry the same sensitivity flag as People data (section 6), so the Head sees only the shared ones, which is how the sample already behaves.

---

## 5. Access: signing in and roles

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

The `EMHUB_VIEWER` switch I added is a development tool only. It must not exist in a release build.

**RBAC for source data**

The backend reads sources with its own read-only service accounts (a GitHub App, a Jira API user, a read-only cloud role). That means the app can see more than any one EM could in the source tools, so the app must **restrict by team mapping**: an EM only receives data for their teams' projects, repos and services. Keep the service accounts narrow, and don't point them at projects that aren't mapped to a team.

---

## 6. Escalation: the data flow

An escalation is an **app-owned record**, created and read through the backend.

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
- **Personal items can't be escalated as they are.** A probation review, a performance concern or a leave reason has a `sensitivity: personal` flag, and the server refuses it, or sends only a redacted summary the EM approves. This protects the product rule that the Head sees no personal data.
- **Visibility** is the author, the recipient, and nobody else by default. A delegate or deputy is an explicit grant with an end date.
- **The thread is append-only.** Messages are not edited or deleted, only added. Corrections are new messages. Resolving closes the thread.
- **Audit:** creation, acknowledgement, replies and reads are logged.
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
- **Cost:** a small container, a managed Postgres, a scheduler, and the API calls above (Cost Explorer being the only one that charges per request). Small, but not zero.

---

## 8. Build order

The aim is to prove each connector against the real thing before building more screens on it.

1. **Foundations.** Backend skeleton with sign-in, the viewer resolved from the org data, the Postgres schema for reference data and measurements, and the first `Remote…Repository` behind the existing protocols. Replace the dev viewer switch.
2. **App-owned records.** Actions, escalations and replies move from the sample files to the backend. These need no external source, and they make the Head and EM views really talk to each other.
3. **Reference data.** HR sync for people and teams, and GitHub sync for repos with the owner property. Show the unowned lists.
4. **Engineering.** GitHub PR and deploy measurements with backfill, then DXI. Add the trend view.
5. **Service.** Help desk webhooks with SLA countdown, then the monitoring SLOs, then crash-free from the stores.
6. **Delivery.** Jira projection and webhooks, then sprint, flow and dependency views, then the roadmap.
7. **Security.** The platform integration, the fix-by policy, certificates.
8. **Finance.** Billing data, tag coverage, anomalies, forecast.
9. **People.** HR leave and the recruiting counts, then EventKit for the EM's own calendar. Last, because it needs the legal conversation first.
10. **Notifications and the cache.** Push for thresholds and replies, and a local cache for fast launch.

Order by risk would also put a **single thin vertical slice first**: one real metric (say, pull request review time from GitHub) from connector to chart, to prove the architecture before the rest.

---

## 9. Decisions I need from you

1. **Backend or local-first?** I recommend a backend (option B). Will this run for a team, or is it a personal tool for now? That decides how much of section 3 to build first.
2. **Where would it be hosted, and who runs it?** Your company's cloud, or a personal one? This changes how sign-in and personal data have to work.
3. **Which systems do you actually use?** For each: help desk, incident tool, security platform, monitoring, HR system, recruiting system, CI/CD, identity provider. The plan above names options. I need the real ones.
4. **Is personal data about your team allowed in a tool like this?** Check with HR or data protection before People is built, not after.
5. **Do you want to drop "Diffs per engineer"?** And how do you define "change failure" and "impact"?
6. **How are repos, services and teams tagged today?** Cost and repo ownership both depend on it.
7. **Is this for you, or will other EMs and the Head use it?** If others will, the sign-in, team mapping and RBAC work is not optional.
