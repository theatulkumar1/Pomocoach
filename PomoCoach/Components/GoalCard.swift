import SwiftUI

struct GoalCard: View {

    // MARK: - Inputs
    let goal: Goal
    let onDelete: () -> Void
    let onEdit: () -> Void

    @State private var showDeleteAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // MARK: - Header
            HStack {
                Text(goal.title)
                    .font(.headline)

                Spacer()

                Button {
                    onEdit()
                } label: {
                    Image(systemName: "pencil")
                }

                Button {
                    showDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }

            // MARK: - Description
            Text(goal.description)
                .font(.caption)
                .foregroundColor(.gray)

            // MARK: - Progress
            VStack(alignment: .leading, spacing: 6) {
                ProgressView(value: goal.progress)
                    .tint(goal.completed ? .green : .blue)

                Text("\(Int(goal.hours)) hrs")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            // MARK: - Footer
            HStack {
                Image(systemName: "calendar")
                Text("Due: \(goal.due.isEmpty ? "Not set" : goal.due)")
                    .font(.caption)

                Spacer()

                Text(priorityText)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(priorityColor.opacity(0.15))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
        .alert("Delete Goal?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                onDelete()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Helpers
    private var priorityText: String {
        switch goal.priority {
        case .high: return "High"
        case .medium: return "Medium"
        case .low: return "Low"
        }
    }

    private var priorityColor: Color {
        switch goal.priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .blue
        }
    }
}

