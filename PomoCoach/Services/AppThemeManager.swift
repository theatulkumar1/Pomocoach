//
//  AppThemeManager.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI
import Combine

class AppThemeManager: ObservableObject {

    @AppStorage("isDarkMode") var isDarkMode: Bool = false

    var colorScheme: ColorScheme? {
        isDarkMode ? .dark : .light
    }
}
