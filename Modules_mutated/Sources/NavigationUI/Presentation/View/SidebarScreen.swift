import DesignSystem
import EMCore
import SessionComponent
import SwiftUI

/// The sidebar: every area, and who is signed in. It reports the area the user
/// picks through `selection`; the app decides what that shows.
struct SidebarScreen: View {
    @Binding var selection: Area?
    let viewer: Viewer
    let todayCount: Int
    let onSwitchAccount: () -> Void

    var body: some View {
        List(selection: $selection) {
            Section {
                row(.today)
                row(.myActions)
            }
            Section(NavigationStrings.sectionAreas) {
                ForEach([Area.engineering, .delivery, .service, .security, .finance, .people]) { row($0) }
            }
            Section(NavigationStrings.sectionPlanning) {
                row(.goals)
                row(.risks)
            }
        }
        .listStyle(.sidebar)
        .dsSidebarStyle()
        .safeAreaInset(edge: .bottom) {
            DSUserFooter(
                name: viewer.name, detail: viewer.summary,
                switchTitle: NavigationStrings.switchAccount, onSwitch: onSwitchAccount
            )
        }
    }

    private func row(_ area: Area) -> some View {
        DSSidebarLabel(area.title, icon: area.icon, count: area == .today ? todayCount : 0)
            .tag(area)
    }
}
