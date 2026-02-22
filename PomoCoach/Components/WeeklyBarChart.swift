//
//  WeeklyBarChart.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//


import SwiftUI

struct WeeklyBarChart: View {

    let data: [Int] = [140, 180, 165, 200, 120, 90, 110]
    let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("Weekly Focus Time")
                .font(.headline)

            Text("Your focus time trend over the past week")
                .font(.caption)
                .foregroundColor(.gray)

            HStack(alignment: .bottom, spacing: 12) {
                ForEach(data.indices, id: \.self) { index in
                    VStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.blue)
                            .frame(height: CGFloat(data[index]))

                        Text(days[index])
                            .font(.caption2)
                    }
                }
            }
            .frame(height: 220)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}
