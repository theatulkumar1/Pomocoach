//
//  AnalyticsView.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct AnalyticsView: View {

    @State private var selectedTab = "Overview"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Analytics")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Track your progress and insights")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    Button("Close") {
                        // optional dismiss
                    }
                }

                // Stat cards
                AnalyticsStatGrid()

                // Segment control
                AnalyticsSegment(selectedTab: $selectedTab)

                // Overview content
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



                Spacer(minLength: 100)
            }
            .padding()
        }
    }
}

