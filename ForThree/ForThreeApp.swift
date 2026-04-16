import SwiftUI
import SwiftData

@main
struct ForThreeApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                WelcomeView()
            }
        }
        .modelContainer(for: [
            DayEntry.self,
            TaskItem.self,
            RuralPlace.self,
            UserProfile.self
        ])
    }
}
 
