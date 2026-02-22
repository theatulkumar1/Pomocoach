//
//  GoalStatCard.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct GoalStatCard: View {

    let value: String
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {

            Image(systemName: icon)
                .foregroundColor(color)
                .padding(10)
                .background(color.opacity(0.15))
                .cornerRadius(10)

            VStack(alignment: .leading) {
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)

                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}
