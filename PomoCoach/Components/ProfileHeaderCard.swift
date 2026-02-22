//
//  ProfileHeaderCard.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct ProfileHeaderCard: View {
    @Binding var showEditProfile: Bool

    var body: some View {
        VStack(spacing: 12) {

            HStack(spacing: 16) {

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .overlay(
                        Text("AK")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text("Atul Kumar")
                        .fontWeight(.bold)

                    Text("Team Leader @ Studio")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text("CSE-DS, 1st Year")
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }

                Spacer()
            }

            Button {
                showEditProfile = true
            } label: {
                Text("Edit Profile")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8)
    }
}

#Preview {
    ProfileHeaderCard(showEditProfile: .constant(false))
        .padding()
        .background(Color(.systemBackground))
}
