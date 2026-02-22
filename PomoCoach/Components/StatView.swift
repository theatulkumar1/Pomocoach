//
//  StatView.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import SwiftUI

struct StatView: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)

            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}


