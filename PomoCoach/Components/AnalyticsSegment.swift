//
//  AnalyticsSegment.swift
//  PomoCoach
//
//  Created by atulkumar on 04/02/26.
//

import SwiftUI

struct AnalyticsSegment: View {

    @Binding var selectedTab: String
    let tabs = ["Overview", "Subjects", "Insights"]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(tabs, id: \.self) { tab in
                Button {
                    withAnimation {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab)
                        .font(.subheadline)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(selectedTab == tab ? Color(.systemGray5) : Color.clear)
                        .cornerRadius(20)
                }
            }
        }
    }
}

