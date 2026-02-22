import SwiftUI

struct ScheduleTaskCard: View {

    // MARK: - Inputs
    let task: ScheduleTask
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var showDeleteAlert = false

    var body: some View {
        HStack(spacing: 16) {

            // MARK: - Time Column
            VStack(spacing: 4) {
                Text(task.startTime)
                    .font(.headline)

                Text("\(task.duration)m")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .frame(width: 60)

            // MARK: - Category Indicator
            Rectangle()
                .fill(categoryColor)
                .frame(width: 4)
                .cornerRadius(2)

            // MARK: - Task Info
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .fontWeight(.semibold)

                Text(task.category.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }

            Spacer()

            // MARK: - Actions
            VStack(spacing: 12) {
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
        }
        .padding()
        .background(task.isCompleted ? Color.green.opacity(0.1) : Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6)
        .alert("Delete Task?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                onDelete()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Helpers
    private var categoryColor: Color {
        switch task.category {
        case .study:
            return .blue
        case .focus:
            return .green
        case .classTask:
            return .purple
        case .pomodoro:
            return .orange
        }
    }
}
