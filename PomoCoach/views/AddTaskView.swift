import SwiftUI
import UserNotifications

struct AddTaskView: View {

    // Callback to parent (ScheduleView)
    let onSave: (ScheduleTask) -> Void

    @Environment(\.dismiss) var dismiss

    // MARK: - Form State
    @State private var title = ""
    @State private var startTime = ""
    @State private var duration = ""
    @State private var category: ScheduleTask.Category = .study

    var body: some View {
        NavigationView {
            Form {

                // MARK: - Task Details
                Section(header: Text("Task Details")) {
                    TextField("Task Title", text: $title)

                    TextField("Start Time (HH:mm)", text: $startTime)
                        .keyboardType(.numbersAndPunctuation)

                    TextField("Duration (minutes)", text: $duration)
                        .keyboardType(.numberPad)
                }

                // MARK: - Category
                Section(header: Text("Category")) {
                    Picker("Type", selection: $category) {
                        ForEach(ScheduleTask.Category.allCases, id: \.self) {
                            Text($0.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Add Task")
            .toolbar {

                // Cancel
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                // Save
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTask()
                    }
                    .disabled(title.isEmpty || startTime.isEmpty)
                }
            }
        }
    }

    // MARK: - Save + Notification
    private func saveTask() {
        let newTask = ScheduleTask(
            title: title,
            startTime: startTime,
            duration: Int(duration) ?? 25,
            category: category,
            isCompleted: false
        )

        // Schedule reminder
        if let reminderDate = convertToDate(time: startTime) {
            NotificationManager.shared.scheduleTaskReminder(
                title: "Time to Focus ⏱️",
                body: "Start working on \(title)",
                date: reminderDate
            )
        }

        onSave(newTask)
        dismiss()
    }

    // MARK: - Time Conversion (HH:mm → Date)
    private func convertToDate(time: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"

        guard let timeDate = formatter.date(from: time) else { return nil }

        let calendar = Calendar.current
        let now = Date()

        let timeComponents = calendar.dateComponents([.hour, .minute], from: timeDate)
        let todayComponents = calendar.dateComponents([.year, .month, .day], from: now)

        return calendar.date(from: DateComponents(
            year: todayComponents.year,
            month: todayComponents.month,
            day: todayComponents.day,
            hour: timeComponents.hour,
            minute: timeComponents.minute
        ))
    }
}
