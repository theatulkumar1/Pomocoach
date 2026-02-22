//
//  PrimaryButton.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String

    var body: some View {
        Text(title)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.indigo)
            .cornerRadius(12)
    }
}

