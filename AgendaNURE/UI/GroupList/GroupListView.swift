//
//  GroupListView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

struct GroupListView: View {
    @State private var isSearching = true
    @State private var searchText: String = ""
    
    @Environment(\.dismiss) var dismiss
    @Environment(\.nureManager) var nureManager
    
    @AppStorage(SharedAppValues.UserDefaults.savedGroups)
    var savedGroups: [NURE.Group] = []
    
    var filteredGroups: [NURE.Group] {
        if searchText.isEmpty {
            return nureManager.groups
        } else {
            return nureManager.groups.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        Group {
            if !nureManager.groups.isEmpty {
                List(filteredGroups) { group in
                    Button {
                        if !savedGroups.contains(group) {
                            savedGroups.append(group)
                        }
                        dismiss()
                    } label: {
                        Text(group.name)
                    }
                }
            } else {
                ProgressView()
            }
        }
        .navigationTitle("Add groups")
        .navigationBarTitleDisplayMode(.inline)
        .task(getGroups)
        .searchable(
            text: $searchText,
            isPresented: $isSearching,
            prompt: "Search groups"
        )
    }
    
    func getGroups() async {
        do {
            try await nureManager.getGroups()
        } catch {
            print(error)
        }
    }
}

#Preview {
    GroupListView()
}
