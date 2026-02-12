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
            Section {
                AppHeaderView(
                    icon: "gearshape.fill",
                    title: "Settings",
                    versionText: nil
                )
            }
            .listRowBackground(Color.clear)
            .frame(maxWidth: .infinity, alignment: .center)
            
            LinkRow(
                icon: "trash",
                label: "Clear cache",
                tint: .red
            ) {
                try? cachesManager.clearAll()
            }
            
            NavigationLinkRow(
                icon: "info.circle",
                label: "About app",
                tint: .blue
            ) {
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
