import DesignSystem
import EMCore
import Foundation
import SessionComponent

extension Area {
    var title: LocalizedStringResource {
        switch self {
        case .today: NavigationStrings.areaToday
        case .myActions: NavigationStrings.areaMyActions
        case .engineering: NavigationStrings.areaEngineering
        case .delivery: NavigationStrings.areaDelivery
        case .service: NavigationStrings.areaService
        case .security: NavigationStrings.areaSecurity
        case .finance: NavigationStrings.areaFinance
        case .people: NavigationStrings.areaPeople
        case .goals: NavigationStrings.areaGoals
        case .risks: NavigationStrings.areaRisks
        }
    }

    var icon: DSIcon {
        switch self {
        case .today: .today
        case .myActions: .myActions
        case .engineering: .engineering
        case .delivery: .delivery
        case .service: .service
        case .security: .security
        case .finance: .finance
        case .people: .people
        case .goals: .goals
        case .risks: .risks
        }
    }
}

extension Viewer {
    /// "Engineering manager · Payments"
    var summary: String {
        switch role {
        case .engineeringManager(let team):
            String(localized: NavigationStrings.footerEngineeringManager(team))
        case .headOfEngineering(let teamCount):
            String(localized: NavigationStrings.footerHeadOfEngineering(teamCount))
        }
    }
}
