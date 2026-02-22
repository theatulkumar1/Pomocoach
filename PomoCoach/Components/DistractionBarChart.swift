//
//  DistractionBarChart.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct DistractionBarChart: View {

    let data: [Int] = [8, 5, 7, 4, 9, 6, 7]
    let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            ForEach(data.indices, id: \.self) { index in
                VStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.orange)
                        .frame(height: CGFloat(data[index]) * 12)

                    Text(days[index])
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
        }
        .frame(height: 160)
    }
}
