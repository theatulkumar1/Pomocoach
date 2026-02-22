//
//  TabItem.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import Foundation

enum TabItem: String, CaseIterable {
    case home = "Home"
    case analytics = "Analytics"
    case schedule = "Schedule"
    case goals = "Goals"
    case profile = "Profile"

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .analytics: return "chart.bar"
        case .schedule: return "calendar"
        case .goals: return "target"
        case .profile: return "person"
        }
    }
}

