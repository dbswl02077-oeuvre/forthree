import SwiftUI
import SwiftData

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("홈", systemImage: "house.fill")
                }
                .tag(0)

            ScheduleView()
                .tabItem {
                    Label("스케줄", systemImage: "calendar")
                }
                .tag(1)

            ExploreView()
                .tabItem {
                    Label("탐색", systemImage: "map.fill")
                }
                .tag(2)

            TaskView()
                .tabItem {
                    Label("할일", systemImage: "checkmark.circle.fill")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("프로필", systemImage: "person.fill")
                }
                .tag(4)
        }
        .tint(.brandOrange)
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [DayEntry.self, TaskItem.self, RuralPlace.self, UserProfile.self], inMemory: true)
}
