import SwiftUI

struct HomeView: View {

    @EnvironmentObject var tabState: TabState
    @EnvironmentObject var appState: AppState

    private let cardRadius: CGFloat = 16
    private let cardSpacing: CGFloat = 18

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: cardSpacing) {

                // MARK: - Header
                VStack(alignment: .leading, spacing: 6) {
                    Text("Hi \(appState.displayName) 👋")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Let’s make today productive")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // MARK: - Today's Progress
                card {
                    VStack(alignment: .leading, spacing: 16) {

                        HStack {
                            Image(systemName: "target")
                                .foregroundColor(.blue)
                            Text("Today's Progress")
                                .fontWeight(.semibold)
                        }

                        VStack(spacing: 10) {
                            HStack {
                                Text("Focus Time")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text("125 / 180 min")
                                    .fontWeight(.medium)
                            }

                            ProgressView(value: 0.7)
                                .tint(.indigo)
                        }

                        HStack(spacing: 24) {
                            StatView(value: "5", label: "Sessions", color: .blue)
                            StatView(value: "7", label: "Streak", color: .green)
                            StatView(value: "92%", label: "Efficiency", color: .purple)
                        }
                    }
                }
                .background(Color.blue.opacity(0.08))

                // MARK: - Action Buttons
                HStack(spacing: 14) {

                    actionButton(
                        title: "Start Focus",
                        icon: "timer",
                        color: .indigo
                    ) {
                        withAnimation {
                            tabState.selectedTab = .schedule
                        }
                    }

                    actionButton(
                        title: "Analytics",
                        icon: "chart.bar",
                        color: Color(.systemGray6),
                        textColor: .primary
                    ) {
                        withAnimation {
                            tabState.selectedTab = .analytics
                        }
                    }
                }

                // MARK: - AI Coach Insights
                card {
                    VStack(alignment: .leading, spacing: 16) {

                        HStack {
                            Image(systemName: "brain.head.profile")
                                .foregroundColor(.purple)
                            Text("AI Coach Insights")
                                .fontWeight(.semibold)
                        }

                        InsightCard(
                            icon: "bolt.fill",
                            title: "Peak Performance Time",
                            description: "You're most focused between 2–4 PM. Schedule complex tasks then.",
                            color: .purple
                        )

                        InsightCard(
                            icon: "clock.fill",
                            title: "Optimal Session Length",
                            description: "Your ideal focus session is 28 minutes.",
                            color: .green
                        )
                    }
                }
                .background(Color(.systemGray6))

                // MARK: - Today's Tasks
                card {
                    VStack(alignment: .leading, spacing: 14) {

                        Text("Today's Tasks")
                            .font(.headline)

                        Text("Keep up the momentum!")
                            .foregroundColor(.gray)

                        TaskRow(title: "Data Structures Assignment", duration: "45 min", priority: .high, completed: true)
                        TaskRow(title: "ML Model Training", duration: "90 min", priority: .high, completed: true)
                        TaskRow(title: "Read Chapter 5 - Algorithms", duration: "60 min", priority: .medium, completed: false)
                        TaskRow(title: "Practice Coding Problems", duration: "30 min", priority: .low, completed: false)
                    }
                }

                // MARK: - Upcoming Sessions
                card {
                    VStack(alignment: .leading, spacing: 14) {

                        Text("Upcoming Sessions")
                            .font(.headline)

                        Text("AI-optimized schedule")
                            .foregroundColor(.gray)

                        NavigationLink {
                            FocusSessionView(
                                block: PomodoroBlock(
                                    task: "Algorithms Reading",
                                    start: "14:30",
                                    end: "14:55",
                                    duration: 25
                                )
                            )
                        } label: {
                            UpcomingSessionRow(
                                time: "14:30",
                                title: "Algorithms Reading",
                                subtitle: "Pomodoro session"
                            )
                        }

                        NavigationLink {
                            FocusSessionView(
                                block: PomodoroBlock(
                                    task: "Coding Practice",
                                    start: "15:15",
                                    end: "15:40",
                                    duration: 25
                                )
                            )
                        } label: {
                            UpcomingSessionRow(
                                time: "15:15",
                                title: "Coding Practice",
                                subtitle: "Pomodoro session"
                            )
                        }
                    }
                }

                Spacer(minLength: 110)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }

    // MARK: - Reusable Card Wrapper
    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(.systemBackground))
            .cornerRadius(cardRadius)
            .shadow(color: .black.opacity(0.05), radius: 6)
    }

    // MARK: - Action Button
    private func actionButton(
        title: String,
        icon: String,
        color: Color,
        textColor: Color = .white,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                Text(title)
                    .fontWeight(.semibold)
            }
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color)
            .cornerRadius(14)
        }
    }
}
