//
//  SettingsView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 03.10.2025.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.cachesManager) var cachesManager
    
    var body: some View {
        List {
            Section {
                ListHeaderView(
                    icon: "gearshape.fill",
                    iconColor: .white,
                    iconBackground: .blue.gradient,
                    title: "Settings",
                    description: "Customize your AgendaNURE experience. Manage notifications, storage, and app info.",
                    showsToggle: false,
                    isToggleOn: .constant(false)
                )
                .listRowInsets(EdgeInsets()) // removes default list padding
                .listRowBackground(Color.clear)
            }
            
            NavigationLink("Notifications") {
                NotificationSettingsView()
            }
            Button("Clear cache", role: .destructive) {
                try? cachesManager.clearAll()
            }
            NavigationLink("About app") {
                AppInfoView()
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
