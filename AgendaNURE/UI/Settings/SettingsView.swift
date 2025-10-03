//
//  SettingsView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 03.10.2025.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.openURL) var openURL
    @Environment(\.cachesManager) var cachesManager
    
    var body: some View {
        List {
            Button("Clear cache", role: .destructive) { try? cachesManager.clearAll() }
            NavigationLink("About app") {
                aboutApp
            }
            Button("More by us") {
                if let url = URL(string: "https://apps.apple.com/ua/developer/george-kyrylenko/id1559597037") {
                    openURL(url)
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    var aboutApp: some View {
        VStack {
            Text("Developed and managed by:").bold()
            Text("Maksym Horobets & Heorhii Kyrylenko").bold()
            Text("This app is brought to you with love by enthusiasts and is not related to the university itself or any its processes. This app uses Mindenit's API - thank you for such an amazing service.").foregroundStyle(.secondary).padding(.vertical)
        }
        .padding()
    }
}

#Preview {
    SettingsView()
}
