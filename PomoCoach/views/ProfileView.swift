import SwiftUI

struct ProfileView: View {

    // MARK: - Global App State
    @EnvironmentObject var appState: AppState

    // MARK: - Local State
    @State private var pushNotifications = true
    @State private var focusReminders = true
    @State private var breakAlerts = true
    @AppStorage("isDarkMode") private var darkMode = false
    @State private var aiOptimization = true

    @State private var showEditProfile = false
    @State private var showAccountSettings = false
    @State private var showSupportAlert = false
    @State private var showSignOutAlert = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {

                // MARK: - Profile Header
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
                            .frame(width: 64, height: 64)
                            .overlay(
                                Text(initials)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            )

                        VStack(alignment: .leading, spacing: 6) {
                            Text(appState.profileName)
                                .fontWeight(.bold)

                            Text(appState.profileRole)
                                .font(.caption)
                                .foregroundColor(.gray)

                            Text(appState.profileBranch)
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
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.06), radius: 8)

                // MARK: - Achievements
                AchievementCard()

                // MARK: - Premium
                PremiumUpgradeCard()

                // MARK: - Settings
                VStack(spacing: 20) {

                    // Notifications
                    SettingsCard(title: "Notifications", icon: "bell") {
                        ToggleRow(
                            title: "Push Notifications",
                            subtitle: "Get notified about sessions",
                            isOn: $pushNotifications
                        )

                        ToggleRow(
                            title: "Focus Reminders",
                            subtitle: "Remind me to start sessions",
                            isOn: $focusReminders
                        )

                        ToggleRow(
                            title: "Break Alerts",
                            subtitle: "Alert me when breaks start",
                            isOn: $breakAlerts
                        )
                    }

                    // Preferences
                    SettingsCard(title: "Preferences", icon: "gearshape") {
                        ToggleRow(
                            title: "Dark Mode",
                            subtitle: "Use dark theme",
                            isOn: $darkMode
                        )

                        ToggleRow(
                            title: "AI Optimization",
                            subtitle: "Auto-adjust schedule",
                            isOn: $aiOptimization
                        )
                    }

                    // Account Actions
                    VStack(spacing: 12) {

                        Button {
                            showAccountSettings = true
                        } label: {
                            SettingsActionRow(
                                title: "Account Settings",
                                icon: "person"
                            )
                        }

                        Button {
                            showSupportAlert = true
                        } label: {
                            SettingsActionRow(
                                title: "Contact Support",
                                icon: "envelope"
                            )
                        }

                        Button(role: .destructive) {
                            showSignOutAlert = true
                        } label: {
                            SettingsActionRow(
                                title: "Sign Out",
                                icon: "arrow.right.square"
                            )
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                }

                Spacer(minLength: 110)
            }
            .padding()
        }

        // MARK: - Sheets
        .sheet(isPresented: $showEditProfile) {
            EditProfileView()
                .environmentObject(appState)
        }


        .sheet(isPresented: $showAccountSettings) {
            AccountSettingsView()
        }

        // MARK: - Alerts
        .alert("Contact Support", isPresented: $showSupportAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Email us at support@pomocoach.app")
        }

        .alert("Sign Out?", isPresented: $showSignOutAlert) {
            Button("Sign Out", role: .destructive) {
                signOut()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }

    // MARK: - Helpers
    private var initials: String {
        let email = appState.userEmail ?? "User"
        return String(email.prefix(2)).uppercased()
    }

    private func signOut() {
        appState.userEmail = nil
        appState.isLoggedIn = false
    }
}
