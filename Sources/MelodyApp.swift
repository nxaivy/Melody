import SwiftUI

@main
struct MelodyApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            Group {
                if model.session != nil {
                    MainTabView()
                } else {
                    AuthView()
                }
            }
            .environmentObject(model)
            .preferredColorScheme(.dark)
            .task {
                await model.restoreSession()
            }
        }
    }
}
