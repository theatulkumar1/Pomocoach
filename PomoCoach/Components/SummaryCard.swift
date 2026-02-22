//
//  SummaryCard.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct SummaryCard: View {

    var body: some View {
        HStack(spacing: 32) {

            SummaryItem(value: "4", label: "Focus Sessions", color: .blue)
            SummaryItem(value: "112", label: "Minutes", color: .purple)
            SummaryItem(value: "3/4", label: "Completed", color: .green)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

struct SummaryItem: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack {
            Text(value)
                .fontWeight(.bold)
                .foregroundColor(color)

            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}
