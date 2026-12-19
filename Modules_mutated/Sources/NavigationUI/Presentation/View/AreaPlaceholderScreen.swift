import DesignSystem
import EMCore
import SwiftUI

/// Stands in for areas that have a design but are not built yet.
struct AreaPlaceholderScreen: View {
    let area: Area

    var body: some View {
        DSScreen {
            DSSectionHeader(area.title)
            Text(NavigationStrings.placeholderMessage).dsTextStyle(.body, .secondary)
        }
        .navigationTitle(Text(area.title))
    }
}
