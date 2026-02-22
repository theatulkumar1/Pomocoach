import SwiftUI

struct TaskRow: View {

    let title: String
    let duration: String
    let priority: Priority
    @State var completed: Bool
    @State private var animate = false

    var body: some View {
        HStack(spacing: 12) {

            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    completed.toggle()
                    animate = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    animate = false
                }
            } label: {
                Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(completed ? .green : .gray)
                    .font(.title3)
                    .scaleEffect(animate ? 1.2 : 1.0)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .fontWeight(.medium)
                    .strikethrough(completed)

                Text(duration)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            PriorityBadge(priority: priority)
        }
        .padding()
        .background(priority.color.opacity(0.12))
        .cornerRadius(12)
    }
}
