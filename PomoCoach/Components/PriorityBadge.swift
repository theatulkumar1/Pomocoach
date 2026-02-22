import SwiftUI

enum Priority {
    case high, medium, low

    var title: String {
        switch self {
        case .high: return "high"
        case .medium: return "medium"
        case .low: return "low"
        }
    }

    var color: Color {
        switch self {
        case .high: return .red
        case .medium: return .black
        case .low: return .gray
        }
    }
}

struct PriorityBadge: View {

    let priority: Priority
    @State private var pressed = false

    var body: some View {
        Text(priority.title)
            .font(.caption2)
            .fontWeight(.bold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(priority.color)
            .foregroundColor(.white)
            .cornerRadius(8)
            .scaleEffect(pressed ? 0.95 : 1.0)
            .opacity(pressed ? 0.7 : 1.0)
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.15)) {
                    pressed = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    pressed = false
                }
            }
    }
}
