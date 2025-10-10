//
//  AppInfoView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 10.10.2025.
//

import SwiftUI

struct AppInfoView: View {
    @Environment(\.openURL) var openURL
    
    var body: some View {
        List {
            Section {
                ListHeaderView(
                    icon: "info.circle.fill",
                    iconColor: .white,
                    iconBackground: .blue.gradient,
                    title: "Developed and managed by:",
                    description: """
            Maksym Horobets & Heorhii Kyrylenko
            
            This app is brought to you with love by enthusiasts and is not related to the university itself or any of its processes. This app uses Mindenit's API - thank you for such an amazing service.
            """,
                    showsToggle: false,
                    isToggleOn: .constant(false) // toggle is off, no toggle shown
                )
            }
            .listRowInsets(EdgeInsets()) // removes default list padding
            .listRowBackground(Color.clear)
            
            Button("More by us", systemImage: "globe") {
                if let url = URL(string: "https://apps.apple.com/ua/developer/george-kyrylenko/id1559597037") {
                    openURL(url)
                }
            }
        }
    }
}

#Preview {
    AppInfoView()
}
