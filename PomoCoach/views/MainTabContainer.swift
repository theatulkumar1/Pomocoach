import SwiftUI

struct MainTabContainer: View {

    @StateObject private var tabState = TabState()

    var body: some View {
        ZStack {

            // Main content controlled by tab state
            Group {
                switch tabState.selectedTab {
                case .home:
                    HomeView()
                case .analytics:
                    AnalyticsDashboardView()
                case .schedule:
                    ScheduleView()
                case .goals:
                    GoalsView()
                case .profile:
                    ProfileView()
                }
            }
            .environmentObject(tabState)
            .padding(.bottom, 80)

            // Custom Bottom Tab Bar
            VStack {
                Spacer()
                CustomTabBar(selectedTab: $tabState.selectedTab)
            }
        }
    }
}

