//
//  PremiumUpgradeCard.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct PremiumUpgradeCard: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack {
                Image(systemName: "crown.fill")
                    .foregroundColor(.orange)

                Text("Upgrade to Premium")
                    .fontWeight(.semibold)

                Text("Pro")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(6)
            }

            Text("Unlock advanced AI insights, unlimited goals, and priority support")
                .font(.caption)
                .foregroundColor(.gray)

            Button {
                print("Upgrade tapped")
            } label: {
                Text("Upgrade Now")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(16)
    }
}

