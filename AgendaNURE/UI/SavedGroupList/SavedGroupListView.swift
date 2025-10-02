//
//  SavedGroupListView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

struct SavedGroupListView: View {
    enum NavigationScreens: Hashable {
        case addGroup
    }
    
    @Environment(\.cachesManager) var cachesManager
    
    @AppStorage(SharedAppValues.UserDefaults.savedGroups)
    var savedGroups: [NURE.Group] = []
    
    var body: some View {
        Group {
            if !savedGroups.isEmpty {
                List(savedGroups) { group in
                    Text(group.name)
                        .swipeActions {
                            Button(role: .destructive) {
                                savedGroups.removeAll { $0.id == group.id }
                                try? cachesManager.clear(for: "schedule_\(group.id)")
                            } label: {
                                Label("Delete", systemImage: "trash.fill")
                            }
                        }
                }
            } else {
                ContentUnavailableView(
                    "No saved groups",
                    systemImage: "person.2.slash",
                    description: Text("Add groups to get started.")
                )
            }
        }
        .navigationTitle("Groups")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .navigationDestination(for: NavigationScreens.self) { screen in
            switch screen {
            case .addGroup:
                GroupListView()
            }
        }
    }
    
    @ToolbarContentBuilder
    var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            
            NavigationLink("Add groups", value: NavigationScreens.addGroup)
                .buttonStyle(.borderedProminent)
            
        }
    }
}

#Preview {
    SavedGroupListView()
}
