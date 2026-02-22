//
//  InsightsAnalyticsView.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct InsightsAnalyticsView: View {

    var body: some View {
        VStack(spacing: 20) {

            // AI Powered Insights
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(.purple)
                    Text("AI-Powered Insights")
                        .font(.headline)
                }

                Text("Personalized recommendations based on your behavior")
                    .font(.caption)
                    .foregroundColor(.gray)

                InsightInfoCard(
                    icon: "arrow.up.right",
                    title: "Excellent Progress!",
                    description: "Your efficiency has improved by 17% over the last 4 weeks. You're completing 92% of planned sessions.",
                    color: .green
                )

                InsightInfoCard(
                    icon: "clock",
                    title: "Optimal Time Window",
                    description: "You're most productive between 2:00 PM – 4:30 PM. Consider scheduling difficult tasks then.",
                    color: .blue
                )

                InsightInfoCard(
                    icon: "bolt",
                    title: "Session Length Tip",
                    description: "Your ideal focus session is 28 minutes, not 25. I've adjusted your schedule to match your natural rhythm.",
                    color: .orange
                )

                InsightInfoCard(
                    icon: "calendar",
                    title: "Weekly Pattern",
                    description: "Thursdays are your most productive days. You might want to tackle complex topics on Thursday mornings.",
                    color: .purple
                )
            }

            // Distraction Analysis
            VStack(alignment: .leading, spacing: 12) {
                Text("Distraction Analysis")
                    .font(.headline)

                Text("Understanding what breaks your flow")
                    .font(.caption)
                    .foregroundColor(.gray)

                DistractionBarChart()

                Text("You've reduced distractions by 44% this week. Keep it up!")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 6)
        }
    }
}
