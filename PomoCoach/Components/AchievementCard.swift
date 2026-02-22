import SwiftUI

struct AchievementCard: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("Your Achievements")
                .font(.headline)

            HStack(spacing: 32) {

                AchievementItem(icon: "flame.fill", value: "7", label: "Day Streak", color: .orange)
                AchievementItem(icon: "star.fill", value: "42", label: "Sessions", color: .yellow)
                AchievementItem(icon: "target", value: "92%", label: "Efficiency", color: .blue)
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.15)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
}

struct AchievementItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)

            Text(value)
                .fontWeight(.bold)

            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}
