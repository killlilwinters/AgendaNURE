//
//  MainTabView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            
            Tab("Agenda", systemImage: "rectangle.3.group") {
                NavigationStack {
                    AgendaView()
                }
            }
            
            Tab("Groups", systemImage: "person.2") {
                NavigationStack {
                    SavedGroupListView()
                }
            }
            
            Tab("Settings", systemImage: "gearshape") {
                NavigationStack {
                    SettingsView()
                }
            }
            
        }
    }
}

#Preview {
    MainTabView()
}
