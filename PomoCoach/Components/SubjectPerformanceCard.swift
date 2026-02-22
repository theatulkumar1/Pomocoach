//
//  SubjectPerformanceCard.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct SubjectPerformanceCard: View {

    let subjects: [(String, Double, Color)] = [
        ("Data Structures", 0.35, .blue),
        ("Machine Learning", 0.30, .purple),
        ("Algorithms", 0.20, .green),
        ("Web Development", 0.15, .orange)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("Subject Performance")
                .font(.headline)

            ForEach(subjects, id: \.0) { subject in
                VStack(alignment: .leading, spacing: 6) {

                    HStack {
                        Text(subject.0)
                            .font(.subheadline)

                        Spacer()

                        Text("\(Int(subject.1 * 100))% of total time")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    ProgressView(value: subject.1)
                        .tint(subject.2)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

