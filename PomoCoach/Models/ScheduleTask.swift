import Foundation

struct ScheduleTask: Identifiable {
    let id = UUID()
    var title: String
    var startTime: String
    var duration: Int
    var category: Category
    var isCompleted: Bool

    enum Category: String, CaseIterable {
        case study = "Study"
        case focus = "Focus"
        case classTask = "Class"
        case pomodoro = "Pomodoro"
    }
}
