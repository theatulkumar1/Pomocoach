//
//  AccountSettingsView.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct AccountSettingsView: View {

    var body: some View {
        VStack {
            Text("Account Settings")
                .font(.title2)
                .fontWeight(.bold)

            Text("Manage your account preferences here.")
                .foregroundColor(.gray)

            Spacer()
        }
        .padding()
    }
}

