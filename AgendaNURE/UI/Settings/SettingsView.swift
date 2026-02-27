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
    @Environment(\.calendarEventManager) var calendarManager

    @AppStorage(SharedAppValues.UserDefaults.savedGroups)
    private var savedGroups: [NURE.Group] = []

    @State private var showClearCacheAlert = false
    @State private var isSyncing = false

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

            // MARK: - Calendar Sync Section
            Section {
                Toggle("Sync to Calendar", isOn: Binding(
                    get: { calendarManager.isEnabled },
                    set: { newValue in
                        Task { await handleToggle(newValue) }
                    }
                ))

                if calendarManager.isEnabled {
                    Picker("Group", selection: Binding(
                        get: { calendarManager.selectedGroupID },
                        set: { newValue in
                            Task { await handleGroupChange(newValue) }
                        }
                    )) {
                        Text("None").tag(NURE.Group.ID?.none)
                        ForEach(savedGroups) { group in
                            Text(group.name).tag(Optional(group.id))
                        }
                    }

                    Picker("Remind me", selection: Binding(
                        get: { calendarManager.alarmOffset },
                        set: { newValue in
                            calendarManager.alarmOffset = newValue
                            Task { await resyncCurrentGroup() }
                        }
                    )) {
                        ForEach(AlarmOffset.allCases) { offset in
                            Text(offset.label).tag(offset)
                        }
                    }
                }

                if isSyncing {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Syncing calendar…")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("Calendar Sync")
            } footer: {
                Text("Syncs your selected group's class schedule to a dedicated 'AgendaNURE' calendar. This effectively acts like notifications, alerting you before lessons.")
            }

            // MARK: - Other Settings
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

    // MARK: - Notification Handlers

    private func handleToggle(_ enabled: Bool) async {
        if enabled {
            let granted = await calendarManager.requestAccess()
            if granted {
                calendarManager.isEnabled = true
                // If a group was previously selected, sync it
                await resyncCurrentGroup()
            } else {
                calendarManager.isEnabled = false
            }
        } else {
            calendarManager.isEnabled = false
            isSyncing = true
            await calendarManager.removeAllEvents()
            isSyncing = false
        }
    }

    private func handleGroupChange(_ newGroupID: NURE.Group.ID?) async {
        let oldGroupID = calendarManager.selectedGroupID
        calendarManager.selectedGroupID = newGroupID

        // Remove old events
        if oldGroupID != nil {
            isSyncing = true
            await calendarManager.removeAllEvents()
        }

        // Schedule new events
        if let groupID = newGroupID {
            isSyncing = true
            await ScheduleSyncService.fetchAndSync(
                groupID: groupID,
                nureManager: nureManager,
                calendarManager: calendarManager
            )
        }

        isSyncing = false
    }

    private func resyncCurrentGroup() async {
        guard calendarManager.isEnabled,
              let groupID = calendarManager.selectedGroupID else {
            return
        }
        isSyncing = true
        await ScheduleSyncService.fetchAndSync(
            groupID: groupID,
            nureManager: nureManager,
            calendarManager: calendarManager
        )
        isSyncing = false
    }
}

#Preview {
    SettingsView()
}
