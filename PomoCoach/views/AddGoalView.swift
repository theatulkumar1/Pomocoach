import SwiftUI

struct AddGoalView: View {

    let onSave: (Goal) -> Void
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var description = ""
    @State private var hours = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Goal Details")) {
                    TextField("Goal title", text: $title)
                    TextField("Description", text: $description)
                    TextField("Target hours", text: $hours)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle("New Goal")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newGoal = Goal(
                            title: title,
                            description: description,
                            progress: 0.0,
                            hours: Double(hours) ?? 0,
                            due: "",
                            priority: .medium,
                            completed: false
                        )
                        onSave(newGoal)
                        dismiss()
                    }
                }
            }
        }
    }
}
