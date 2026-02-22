import Foundation
import Combine   // ✅ REQUIRED (THIS FIXES EVERYTHING)

final class ScheduleViewModel: ObservableObject {

    // MARK: - Published UI States
    @Published var riskScore: Double? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    // MARK: - Predict Procrastination Risk
    func predictRisk(for task: ScheduleTask) {
        isLoading = true
        errorMessage = nil

        let request = RiskRequest(
            time_of_day: extractHour(from: task.startTime),
            task_type: task.category.rawValue,
            planned_minutes: task.duration
        )

        APIService.shared.predictRisk(request: request) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false

                switch result {
                case .success(let response):
                    self?.riskScore = response.risk_score

                case .failure(let error):
                    self?.riskScore = nil
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Helpers
    private func extractHour(from time: String) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"

        if let date = formatter.date(from: time) {
            return Calendar.current.component(.hour, from: date)
        } else {
            return Calendar.current.component(.hour, from: Date())
        }
    }
}
