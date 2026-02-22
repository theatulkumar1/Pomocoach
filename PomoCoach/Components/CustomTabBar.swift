//
//  CustomTabBar.swift
//  PomoCoach
//
//  Created by atulkumar on 03/02/26.
//

import SwiftUI

struct CustomTabBar: View {

    @Binding var selectedTab: TabItem

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.self) { tab in
                tabButton(tab)
            }
        }
        .padding(8)
        .background(Color.white)
        .cornerRadius(22)
        .shadow(color: .black.opacity(0.08), radius: 10)
        .padding(.horizontal)
        .padding(.bottom, 10)
    }

    private func tabButton(_ tab: TabItem) -> some View {
        Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 18, weight: .semibold))

                Text(tab.rawValue)
                    .font(.caption2)
            }
            .foregroundColor(selectedTab == tab ? .blue : .gray)
            .scaleEffect(selectedTab == tab ? 1.1 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: selectedTab)

            .frame(maxWidth: .infinity)
        }
    }
}

