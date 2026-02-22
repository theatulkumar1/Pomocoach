import SwiftUI

struct GoalsView: View {

    // MARK: - STATE (SOURCE OF TRUTH)
    @State private var goals: [Goal] = [
        Goal(
            title: "Master Data Structures",
            description: "Complete all DSA topics before mid-sem exam",
            progress: 0.7,
            hours: 50,
            due: "March 15, 2026",
            priority: .high,
            completed: false
        ),
        Goal(
            title: "Learn SwiftUI",
            description: "Build iOS app proficiency",
            progress: 0.6,
            hours: 30,
            due: "March 30, 2026",
            priority: .medium,
            completed: false
        )
    ]

    @State private var showAddGoal = false
    @State private var editingGoal: Goal? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {

                // MARK: - Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Goals")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Track your learning objectives")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    Button {
                        showAddGoal = true
                    } label: {
                        HStack {
                            Image(systemName: "plus")
                            Text("New Goal")
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }

                // MARK: - Goals List (DYNAMIC)
                ForEach(goals) { goal in
                    GoalCard(
                        goal: goal,
                        onDelete: {
                            goals.removeAll { $0.id == goal.id }
                        },
                        onEdit: {
                            editingGoal = goal
                        }
                    )

                }

                Spacer(minLength: 110)
            }
            .padding()
        }

        // MARK: - ADD GOAL
        .sheet(isPresented: $showAddGoal) {
            AddGoalView { newGoal in
                goals.append(newGoal)   // 🔥 UI updates instantly
            }
        }

        // MARK: - EDIT GOAL
        .sheet(item: $editingGoal) { goal in
            EditGoalView(goal: goal) { updatedGoal in
                if let index = goals.firstIndex(where: { $0.id == updatedGoal.id }) {
                    goals[index] = updatedGoal   // 🔥 UI updates instantly
                }
            }
        }
    }
}
