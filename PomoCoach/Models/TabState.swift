//
//  TabState.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import Combine
import Foundation

class TabState: ObservableObject {
    @Published var selectedTab: TabItem = .home
}

