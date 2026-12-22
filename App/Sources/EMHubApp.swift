import SwiftUI

@main
struct EMHubApp: App {
    /// Built once for the app's lifetime.
    @State private var model = AppModel(databaseURL: AppModel.databaseURL(environment: ProcessInfo.processInfo.environment))

    var body: some Scene {
        WindowGroup {
            AppRoot(model: model)
        }
        .defaultSize(width: 1440, height: 900)
        .windowResizability(.contentMinSize)
    }
}
