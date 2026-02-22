import Foundation

// MARK: - Risk Prediction
struct RiskRequest: Codable {
    let time_of_day: Int
    let task_type: String
    let planned_minutes: Int
}

struct RiskResponse: Codable {
    let risk_score: Double
}

// MARK: - Analytics
struct WeeklyAnalyticsResponse: Codable {
    let total_focus_minutes: Int
    let sessions: Int
    let efficiency: Double
}
