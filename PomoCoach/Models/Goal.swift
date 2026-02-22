import Foundation

struct Goal: Identifiable {
    let id = UUID()

    var title: String
    var description: String
    var progress: Double
    var hours: Double
    var due: String
    var priority: Priority
    var completed: Bool

    enum Priority {
        case high
        case medium
        case low
    }
}
