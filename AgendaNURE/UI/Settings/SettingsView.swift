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
                AboutAppView()
            }

        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
}
