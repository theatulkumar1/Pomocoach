//
//  AnalyticsStatGrid.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct AnalyticsStatGrid: View {

    var body: some View {
        LazyVGrid(columns: [GridItem(), GridItem()], spacing: 16) {

            AnalyticsStatCard(
                icon: "clock.fill",
                value: "18.5h",
                title: "Total Focus Time",
                color: .blue
            )

            AnalyticsStatCard(
                icon: "checkmark.circle.fill",
                value: "42",
                title: "Sessions Completed",
                color: .green
            )

            AnalyticsStatCard(
                icon: "bolt.fill",
                value: "7 days",
                title: "Current Streak",
                color: .orange
            )

            AnalyticsStatCard(
                icon: "brain.head.profile",
                value: "92%",
                title: "Avg Efficiency",
                color: .purple
            )
        }
    }
}

struct AnalyticsStatCard: View {

    let icon: String
    let value: String
    let title: String
    let color: Color

    var body: some View {
        VStack(spacing: 10) {

            Image(systemName: icon)
                .foregroundColor(color)
                .padding(10)
                .background(color.opacity(0.15))
                .cornerRadius(10)

            Text(value)
                .font(.title3)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

