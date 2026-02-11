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
    @State private var lastError: Error?
    
    @Environment(\.dismiss) var dismiss
    @Environment(\.nureManager) var nureManager
    
    @AppStorage(SharedAppValues.UserDefaults.savedGroups)
    var savedGroups: [NURE.Group] = []
    
    var filteredGroups: [NURE.Group] {
        if searchText.isEmpty {
            nureManager.groups
        } else {
            nureManager.groups.filter {
                let filteredName = $0.name.filterByLetterAndNumber
                let filteredSearchText = searchText.filterByLetterAndNumber
                
                return filteredName.localizedCaseInsensitiveContains(filteredSearchText)
            }
        }
    }
    
    var body: some View {
        Group {
            switch contentState {
            case .loading:
                ProgressView()
                
            case .hasGroups(let groups):
                List(groups) { group in
                    Button {
                        if !savedGroups.contains(group) {
                            savedGroups.append(group)
                        }
                        dismiss()
                    } label: {
                        Text(group.name)
                    }
                }
                
            case .error(let error):
                VStack(spacing: 16) {
                    ContentUnavailableView(
                        "Failed to load groups",
                        systemImage: "exclamationmark.triangle",
                        description: Text(error.localizedDescription)
                    )
                    Button("Retry") {
                        lastError = nil
                        Task { await getGroups() }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
        }
        .navigationTitle("Add groups")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await getGroups()
        }
        .searchable(
            text: $searchText,
            isPresented: $isSearching,
            prompt: "Search groups"
        )
    }
    
    // MARK: - Data Loading
    func getGroups() async {
        do {
            try await nureManager.getGroups()
        } catch {
            await MainActor.run {
                lastError = error
            }
        }
    }
}

// MARK: - ContentState
extension GroupListView {
    private enum ContentState {
        case loading
        case hasGroups([NURE.Group])
        case error(Error)
    }
    
    private var contentState: ContentState {
        if let error = lastError {
            return .error(error)
        }
        return nureManager.groups.isEmpty ? .loading : .hasGroups(filteredGroups)
    }
}

#Preview {
    GroupListView()
}
