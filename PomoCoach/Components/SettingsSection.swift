import SwiftUI

struct SettingsSection: View {

    let onAccountSettings: () -> Void
    let onContactSupport: () -> Void
    let onSignOut: () -> Void

    @Binding var pushNotifications: Bool
    @Binding var focusReminders: Bool
    @Binding var breakAlerts: Bool
    @Binding var darkMode: Bool
    @Binding var aiOptimization: Bool

    var body: some View {
        VStack(spacing: 20) {

            // MARK: Notifications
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
                    subtitle: "Alert me when break starts",
                    isOn: $breakAlerts
                )
            }

            // MARK: Preferences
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

            // MARK: Account Actions
            VStack(spacing: 12) {

                NavigationLink {
                    Text("Account Settings")
                } label: {
                    SettingsActionRow(title: "Account Settings", icon: "person")
                }

                NavigationLink {
                    Text("Contact Support")
                } label: {
                    SettingsActionRow(title: "Contact Support", icon: "envelope")
                }

                Button(role: .destructive) {
                    print("Sign Out")
                } label: {
                    SettingsActionRow(title: "Sign Out", icon: "arrow.right.square")
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
        }
    }
}

//
// MARK: - Helper Views (DEFINED HERE)
//

struct SettingsCard<Content: View>: View {

    let title: String
    let icon: String
    let content: Content

    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            HStack {
                Image(systemName: icon)
                Text(title)
                    .fontWeight(.semibold)
            }

            content
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

struct ToggleRow: View {

    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}

struct SettingsActionRow: View {

    let title: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
            Text(title)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
    }
}
