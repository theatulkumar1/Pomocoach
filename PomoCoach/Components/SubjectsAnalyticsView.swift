//
//  SubjectsAnalyticsView.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct SubjectsAnalyticsView: View {

    var body: some View {
        VStack(spacing: 20) {

            // Study Time by Subject
            VStack(alignment: .leading, spacing: 12) {
                Text("Study Time by Subject")
                    .font(.headline)

                Text("How you're distributing your focus")
                    .font(.caption)
                    .foregroundColor(.gray)

                SubjectPieChart()
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 6)

            // Subject Performance
            SubjectPerformanceCard()
        }
    }
}
