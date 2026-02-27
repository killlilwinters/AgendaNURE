//
//  AgendaView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 03.10.2025.
//

import SwiftUI

struct AgendaView: View {
    @Environment(\.nureManager) var nureManager
    @Environment(\.nextEventTracker) var nextEventTracker
    @Environment(\.lessonLinksManager) var linksManager
    @Environment(\.calendarEventManager) var calendarManager
    @Environment(\.openURL) var openURL
    
    @AppStorage(SharedAppValues.UserDefaults.savedGroups)
    private var savedGroups: [NURE.Group] = []
    
    @State private var selectedGroup: NURE.Group?
    @State private var lastError: Error?
    
    var body: some View {
        Group {
            switch contentState {
            case .noGroupSelected:
                ContentUnavailableView(
                    "Please select a group.",
                    systemImage: "person.3",
                    description: Text("Choose a group from the list to see its schedule.")
                )
                
            case .loading:
                ProgressView()
                
            case .emptySchedule:
                ContentUnavailableView(
                    "No schedule",
                    systemImage: "rectangle.3.group.dashed",
                    description: Text("Looks like this group does not have a schedule")
                )
                
            case .hasEntries(let entries):
                VStack {
                    VStack(alignment: .leading) {
                        if let next = nextEventTracker.nextEvent {
                            switch next {
                            case .inProgress(let entry, let nextDate):
                                Text("Currently in: ") + Text("\(entry.subject.brief)").bold()
                                Text("Ends in: ") + Text(nextDate, style: .timer).bold()
                            case .waiting(let entry, let nextDate):
                                Text("Next entry: ") + Text("\(entry.subject.brief)").bold()
                                Text("Starts in: ") + Text(nextDate, style: .timer).bold()
                            }
                        }
                    }
                    
                    ScrollView(.vertical) {
                        ScheduleView(schedule: entries)
                            .id(selectedGroup?.id)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
                
            case .error(let error):
                VStack {
                    ContentUnavailableView(
                        "Failed to load schedule",
                        systemImage: "exclamationmark.triangle",
                        description: Text(error.localizedDescription)
                    )
                    Button("Retry") {
                        lastError = nil
                        Task { await loadEntries() }
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                }
            }
        }
        .onChange(of: selectedGroup) {
            Task {
                if lastError != nil {
                    lastError = nil
                }
                
                await loadEntries()
            }
        }
        .onChange(of: savedGroups) {
            if savedGroups.isEmpty {
                selectedGroup = nil
            } else if selectedGroup == nil {
                selectedGroup = savedGroups.first
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Menu {
                    ForEach(savedGroups) { group in
                        Button {
                            selectedGroup = group
                        } label: {
                            HStack {
                                Text(group.name)
                                if selectedGroup == group {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(selectedGroup?.name ?? "Select group")
                            .font(.headline)
                        Image(systemName: "chevron.down")
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                if case .inProgress(let entry, _) = nextEventTracker.nextEvent {
                    let links = linksManager.links(for: entry.subject.id, type: entry.type)
                    if !links.isEmpty {
                        Menu {
                            ForEach(links) { link in
                                Button {
                                    if let url = URL(string: link.url) {
                                        openURL(url)
                                    }
                                } label: {
                                    Label(link.title, systemImage: "arrow.up.right.circle")
                                }
                            }
                        } label: {
                            Image(systemName: "link")
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if selectedGroup == nil {
                selectedGroup = savedGroups.first
            }
        }
    }
    
    // MARK: - State Handling
    private enum ContentState {
        case noGroupSelected
        case loading
        case emptySchedule
        case hasEntries([NURE.ScheduleEntry])
        case error(Error)
    }
    
    private var contentState: ContentState {
        if let error = lastError {
            return .error(error)
        }
        
        guard let selectedGroup else {
            return .noGroupSelected
        }
        
        guard let entries = nureManager.schedules[selectedGroup.id]?.entries else {
            return .loading
        }
        
        return entries.isEmpty ? .emptySchedule : .hasEntries(entries)
    }
    
    // MARK: - Data Loading
    private func loadEntries() async {
        guard let selectedGroup,
              !nureManager.schedules.keys.contains(selectedGroup.id) else {
            // Even if we didn't need to fetch, sync calendar events
            await syncCalendarIfNeeded()
            return
        }
        do {
            try await nureManager.getEntries(for: selectedGroup.id)
            // After loading entries, sync calendar events for the notification group
            await syncCalendarIfNeeded()
        } catch {
            lastError = error
        }
    }

    private func syncCalendarIfNeeded() async {
        await ScheduleSyncService.syncIfNeeded(
            viewedGroupID: selectedGroup?.id,
            nureManager: nureManager,
            calendarManager: calendarManager
        )
    }
}

#Preview {
    NavigationStack {
        AgendaView()
    }
}
