import SwiftUI

struct AnalyticsDashboardView: View {

    @State private var selectedTab: String = "Overview"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Header
                VStack(alignment: .leading, spacing: 6) {
                    Text("Analytics")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Track your progress and insights")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                // MARK: - Stats Grid (Always visible)
                AnalyticsStatGrid()

                // MARK: - Segment Control
                AnalyticsSegment(selectedTab: $selectedTab)

                // MARK: - Dynamic Content
                Group {
                    if selectedTab == "Overview" {
                        WeeklyBarChart()
                        EfficiencyLineChart()
                    }

                    if selectedTab == "Subjects" {
                        SubjectsAnalyticsView()
                    }

                    if selectedTab == "Insights" {
                        InsightsAnalyticsView()
                    }
                }

                Spacer(minLength: 110) // space for bottom tab bar
            }
            .padding()
        }
    }
}
