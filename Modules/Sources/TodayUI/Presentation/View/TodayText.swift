import DesignSystem
import EMCore
import Foundation
import TodayComponent

// Turns domain values into text for the screen, in the user's language.
// Numbers, money, dates and durations are formatted with Foundation's format
// styles, so they follow the user's region.

extension Area {
    var title: LocalizedStringResource {
        switch self {
        case .today: TodayStrings.areaToday
        case .myActions: TodayStrings.areaMyActions
        case .engineering: TodayStrings.areaEngineering
        case .delivery: TodayStrings.areaDelivery
        case .service: TodayStrings.areaService
        case .security: TodayStrings.areaSecurity
        case .finance: TodayStrings.areaFinance
        case .people: TodayStrings.areaPeople
        case .goals: TodayStrings.areaGoals
        case .risks: TodayStrings.areaRisks
        }
    }
}

extension Tone {
    var designTone: DSTone {
        switch self {
        case .neutral: .neutral
        case .good: .good
        case .warn: .warn
        case .bad: .bad
        }
    }
}

extension AttentionLevel {
    var title: LocalizedStringResource {
        switch self {
        case .now: TodayStrings.levelNow
        case .today: TodayStrings.levelToday
        case .soon: TodayStrings.levelSoon
        case .escalated: TodayStrings.levelEscalated
        case .incident: TodayStrings.levelIncident
        case .threshold: TodayStrings.levelThreshold
        }
    }

    var badgeTone: DSBadgeTone {
        switch self {
        case .now: .red
        case .today, .incident, .threshold: .amber
        case .soon: .neutral
        case .escalated: .navy
        }
    }

    var tone: DSTone {
        switch self {
        case .now, .incident: .bad
        case .today, .threshold: .warn
        case .soon, .escalated: .neutral
        }
    }
}

extension AttentionItem {
    /// "checkout-web · Engineering"
    var detailLine: String {
        String(localized: TodayStrings.rowDetail(detail, String(localized: area.title)))
    }

    /// "Now · Service"
    var eyebrow: String {
        String(localized: TodayStrings.panelEyebrow(String(localized: level.title), String(localized: area.title)))
    }

    var ownerText: String {
        if response?.isAcknowledged == true { return String(localized: TodayStrings.headAcknowledged) }
        return switch owner {
        case .person(let name): name
        case .you: String(localized: TodayStrings.ownerYou)
        case .team: String(localized: TodayStrings.ownerTeam)
        case .unassigned: String(localized: TodayStrings.ownerUnassigned)
        }
    }

    /// "5h", "2d". Empty when it doesn't apply.
    var waitingText: String {
        waiting?.formatted(.units(allowed: [.days, .hours, .minutes], width: .narrow, maximumUnitCount: 1)) ?? ""
    }
}

extension FactLabel {
    var title: LocalizedStringResource {
        switch self {
        case .ticket: TodayStrings.factTicket
        case .slaLeft: TodayStrings.factSlaLeft
        case .owner: TodayStrings.factOwner
        case .service: TodayStrings.factService
        case .linkedWork: TodayStrings.factLinkedWork
        case .yesterday: TodayStrings.factYesterday
        case .average: TodayStrings.factAverage
        case .certificate: TodayStrings.factCertificate
        case .expiresIn: TodayStrings.factExpiresIn
        case .workItem: TodayStrings.factWorkItem
        case .waitingOn: TodayStrings.factWaitingOn
        case .blockedFor: TodayStrings.factBlockedFor
        case .repository: TodayStrings.factRepository
        case .openPullRequests: TodayStrings.factOpenPullRequests
        case .longestWait: TodayStrings.factLongestWait
        case .person: TodayStrings.factPerson
        case .dueIn: TodayStrings.factDueIn
        case .renews: TodayStrings.factRenews
        case .costPerYear: TodayStrings.factCostPerYear
        }
    }
}

extension FactValue {
    var text: String {
        switch self {
        case .text(let text): text
        case .duration(let duration): duration.formatted(.units(allowed: [.days, .hours, .minutes], width: .wide, maximumUnitCount: 1))
        case .count(let count): count.formatted()
        case .money(let amount, let code): amount.formatted(.currency(code: code))
        case .date(let date): date.formatted(.dateTime.day().month(.wide))
        }
    }
}

extension Fact {
    var designFact: DSFact {
        DSFact(label: label.title, value: value.text)
    }
}

extension Figure {
    var text: String {
        switch self {
        case .days(let days):
            String(localized: TodayStrings.figureDays(days.formatted(.number.precision(.fractionLength(0...1)))))
        case .percent(let fraction):
            fraction.formatted(.percent.precision(.fractionLength(0)))
        case .count(let count):
            count.formatted()
        case .money(let amount, let code):
            amount.formatted(.currency(code: code).precision(.fractionLength(0)))
        case .ratio(let part, let whole):
            String(localized: TodayStrings.figureRatio(part, whole))
        }
    }
}

extension StatNote {
    var text: String {
        switch self {
        case .leadTimeImproving: String(localized: TodayStrings.noteLeadTimeImproving)
        case .sprintDay(let day, let length): String(localized: TodayStrings.noteSprintDay(day, length))
        case .slasDueToday: String(localized: TodayStrings.noteSlasDueToday)
        case .certificateExpires(let days): String(localized: TodayStrings.noteCertificateExpires(days))
        case .yesterdayChange(let percent): String(localized: TodayStrings.noteYesterdayChange(percent))
        case .peopleInToday: String(localized: TodayStrings.notePeopleInToday)
        }
    }
}

extension EscalationFailure {
    var text: String {
        switch self {
        case .unavailable: String(localized: TodayStrings.escalateFailed)
        case .alreadyEscalated: String(localized: TodayStrings.escalateAlready)
        case .personal: String(localized: TodayStrings.panelPersonal)
        case .notFound: String(localized: TodayStrings.escalateGone)
        }
    }
}

extension ScreenAnnouncement {
    var designAnnouncement: DSAnnouncement {
        switch kind {
        case .itemEscalated:
            DSAnnouncement(id: id, text: String(localized: TodayStrings.announceEscalated(subject)))
        case .itemAcknowledged:
            DSAnnouncement(id: id, text: String(localized: TodayStrings.headAnnounceAcknowledged(subject)))
        case .replySent:
            DSAnnouncement(id: id, text: String(localized: TodayStrings.headAnnounceReplied(subject)))
        }
    }
}

// MARK: Head of Engineering

extension HeadItem {
    /// "Payments · Sam Okafor: “I need a second engineer”".
    var detailLine: String {
        let teamsText = teams.isEmpty ? String(localized: TodayStrings.headAllTeams) : teams.formatted(.list(type: .and))
        let said = escalatedBy.map { name in
            detail.isEmpty ? name : String(localized: TodayStrings.headEscalated(name, detail))
        } ?? detail
        return String(localized: TodayStrings.headDetail(teamsText, said))
    }

    /// "2d", "14h".
    var waitingText: String {
        waiting.formatted(.units(allowed: [.days, .hours, .minutes], width: .narrow, maximumUnitCount: 1))
    }
}

extension DeliveryGlance {
    var text: String {
        switch self {
        case .sprintOnTrack: String(localized: TodayStrings.deliverySprintOnTrack)
        case .kanbanFlowSteady: String(localized: TodayStrings.deliveryKanbanSteady)
        case .late(let name, let duration):
            String(localized: TodayStrings.deliveryLate(
                name, duration.formatted(.units(allowed: [.weeks, .days], width: .wide, maximumUnitCount: 1))
            ))
        }
    }
}

extension SpendGlance {
    var text: String {
        switch self {
        case .onBudget: String(localized: TodayStrings.spendOnBudget)
        case .over(let fraction): String(localized: TodayStrings.spendOver(fraction.formatted(.percent.precision(.fractionLength(0)))))
        }
    }
}

extension TeamGlance {
    var peopleText: String {
        openRoles == 0
            ? String(localized: TodayStrings.peopleFull(size))
            : String(localized: TodayStrings.peopleOpen(size, openRoles))
    }
}

extension HeadItem {
    /// Shown where the manager's name goes in the list once the item is acknowledged.
    var acknowledgedText: String { isAcknowledged ? String(localized: TodayStrings.headAcknowledged) : "" }

    /// Who, which teams and how long, for the panel.
    var facts: [DSFact] {
        var facts = [DSFact(label: String(localized: TodayStrings.headFactTeams), value: teamsText)]
        if let escalatedBy {
            facts.append(DSFact(label: String(localized: TodayStrings.headFactFrom), value: escalatedBy))
        }
        facts.append(DSFact(label: String(localized: TodayStrings.headFactWaiting), value: waitingText))
        return facts
    }

    var teamsText: String {
        teams.isEmpty ? String(localized: TodayStrings.headAllTeams) : teams.formatted(.list(type: .and))
    }
}

/// Which side of an escalation the person using the screen is on.
enum ThreadViewer {
    case manager
    case headOfEngineering
}

extension ThreadMessage {
    /// Your own messages say "You" and sit in a tinted box.
    func designMessage(viewer: ThreadViewer) -> DSThreadMessage {
        let isOwn: Bool
        let name: String
        switch (author, viewer) {
        case (.headOfEngineering, .headOfEngineering), (.manager, .manager):
            isOwn = true
            name = String(localized: TodayStrings.headYou)
        case (.headOfEngineering, .manager):
            isOwn = false
            name = String(localized: TodayStrings.headRoleName)
        case (.manager(let person), .headOfEngineering):
            isOwn = false
            name = person
        }
        let when = date.formatted(.dateTime.day().month(.abbreviated).hour().minute())
        return DSThreadMessage(
            id: id, author: name, when: when, text: text, isOwn: isOwn,
            spoken: String(localized: TodayStrings.headMessageWhen(name, when))
        )
    }
}

extension HeadItemActionFailure {
    var text: String {
        switch self {
        case .unavailable: String(localized: TodayStrings.headActionFailed)
        case .gone: String(localized: TodayStrings.headActionGone)
        }
    }
}
