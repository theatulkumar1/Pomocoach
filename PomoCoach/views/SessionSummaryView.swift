//
//  SessionSummaryView.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import SwiftUI

struct SessionSummaryView: View {
    var body: some View {
        VStack(spacing: 20) {

            Text("Session Complete 🎉")
                .font(.largeTitle)

            Text("Focus Score: 80%")

            Button("Continue") {
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

