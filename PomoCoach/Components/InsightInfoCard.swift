//
//  InsightInfoCard.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct InsightInfoCard: View {

    let icon: String
    let title: String
    let description: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {

            Image(systemName: icon)
                .foregroundColor(color)
                .padding(10)
                .background(color.opacity(0.15))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(color.opacity(0.08))
        .cornerRadius(14)
    }
}
