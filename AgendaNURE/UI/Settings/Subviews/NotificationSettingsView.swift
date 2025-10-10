//
//  NotificationSettingsView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 10.10.2025.
//

import SwiftUI

struct NotificationSettingsView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.lessonScheduler) private var lessonScheduler

    @State private var areNotificationsAuthorized = true

    @AppStorage(SharedAppValues.UserDefaults.savedGroups)
    private var savedGroups: [NURE.Group] = []

    var body: some View {
        List {
            headerSection
            issuesSection
            settingsSection
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: scenePhase) { // Re-runs when scenePhase changes
            await updateAuthorizationStatus()
        }
    }

    // MARK: - View Components

    @ViewBuilder
    private var headerSection: some View {
        Section {
            ListHeaderView(
                icon: "bell.fill",
                iconColor: .white,
                iconBackground: .orange.gradient,
                title: "Notifications",
                description: "Manage lesson notifications and select which group to track.",
                showsToggle: true,
                toggleLabel: "Turn on notifications?",
                isToggleOn: notificationsToggleBinding
            )
            .badge("BETA")
            .listRowInsets(EdgeInsets())
            .disabled(isToggleDisabled)
        }
    }

    @ViewBuilder
    private var issuesSection: some View {
        if !areNotificationsAuthorized || savedGroups.isEmpty {
            Section("Issues") {
                if savedGroups.isEmpty {
                    UserAlertNotificationView(
                        title: "No Saved Groups",
                        subtitle: "Add groups to get started.",
                        color: .blue
                    )
                } else if !areNotificationsAuthorized {
                    UserAlertNotificationView(
                        title: "Notifications Disabled",
                        subtitle: "Notifications for this app are currently disabled. Go to system settings to enable them.",
                        color: .orange
                    )
                }
            }
            .listRowBackground(Color.clear)
        }
    }

    @ViewBuilder
    private var settingsSection: some View {
        if !savedGroups.isEmpty {
            Group {
                Section("Tracked group") {
                    Picker("Select group", selection: trackedGroupBinding) {
                        Text("None").tag(nil as NURE.Group.ID?)
                        ForEach(savedGroups) { group in
                            Text(group.name).tag(group.id as NURE.Group.ID?)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section {
                    Button("Reschedule notifications") {
                        Task {
                            try? await lessonScheduler.scheduleUpcomingLessons()
                        }
                    }
                }
            }
            .disabled(!lessonScheduler.areNotificationsEnabled)
        }
    }

    // MARK: - Computed Properties & Bindings

    private var isToggleDisabled: Bool {
        savedGroups.isEmpty
    }

    private var notificationsToggleBinding: Binding<Bool> {
        Binding(
            get: { lessonScheduler.areNotificationsEnabled },
            set: { newValue in
                Task {
                    try? await lessonScheduler.requestAuthorization()
                    
                    lessonScheduler.areNotificationsEnabled = newValue
                    
                    // If notifications are enabled for the first time, track the first saved group
                    if newValue, lessonScheduler.trackedGroup == nil, let firstGroup = savedGroups.first {
                        lessonScheduler.trackedGroup = firstGroup.id
                    }
                    
                    await updateAuthorizationStatus()
                }
            }
        )
    }

    private var trackedGroupBinding: Binding<NURE.Group.ID?> {
        Binding(
            get: {
                // Ensure the currently tracked group is valid and exists in savedGroups
                savedGroups.contains(where: { $0.id == lessonScheduler.trackedGroup })
                ? lessonScheduler.trackedGroup
                : nil
            },
            set: { lessonScheduler.trackedGroup = $0 }
        )
    }

    // MARK: - Helper Methods

    private func updateAuthorizationStatus() async {
        areNotificationsAuthorized = await lessonScheduler.areNotificationsAuthorized()
        if !areNotificationsAuthorized || savedGroups.isEmpty {
            lessonScheduler.areNotificationsEnabled = false
        }
    }
}

#Preview {
    NavigationStack {
        NotificationSettingsView()
    }
}
