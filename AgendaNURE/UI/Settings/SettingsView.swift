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
    @Environment(\.nureManager) var nureManager
    
    @State private var showClearCacheAlert = false
    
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
                showClearCacheAlert = true
            }
            .alert("Clear Cache?", isPresented: $showClearCacheAlert) {
                Button("Clear", role: .destructive) {
                    nureManager.reset()
                    try? cachesManager.clearAll()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will delete all cached schedules and groups. This is useful if you are seeing outdated or incorrect data. All information will be re-downloaded automatically.")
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
