//
//  MotivationCard.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct MotivationCard: View {

    var body: some View {
        HStack(spacing: 12) {

            Image(systemName: "target")
                .foregroundColor(.orange)
                .padding(10)
                .background(Color.orange.opacity(0.15))
                .cornerRadius(10)

            VStack(alignment: .leading) {
                Text("You're doing great!")
                    .fontWeight(.semibold)

                Text("You've completed 1 goal this month and are making steady progress on 3 more. Keep up the excellent work!")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(16)
    }
}
