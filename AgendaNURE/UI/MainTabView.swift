//
//  MainTabView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI
import StoreKit

struct MainTabView: View {
    @Environment(\.requestReview) private var requestReview
    @AppStorage(SharedAppValues.UserDefaults.launchTimes) var launchTimes: Int = 0
    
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
        .onAppear {
            launchTimes += 1
            
            if launchTimes >= 3 {
                requestReview()
                launchTimes = 0
            }
        }
    }
}

#Preview {
    MainTabView()
}
