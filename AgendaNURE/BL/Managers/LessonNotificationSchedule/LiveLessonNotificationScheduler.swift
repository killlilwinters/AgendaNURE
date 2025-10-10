//
//  LiveLessonNotificationScheduler.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 10.10.2025.
//

import Foundation
import UserNotifications
import BackgroundTasks
import SwiftUI

@Observable
final class LiveLessonNotificationScheduler: LessonNotificationScheduler {
    private let notificationCenter = UNUserNotificationCenter.current()
    private let backgroundTaskId = "com.maksymhorobets.geolenko.AgendaNURE.refreshLessons"
    private weak var manager: NUREManager?
    
    var areNotificationsEnabled: Bool {
        get {
            access(keyPath: \.trackedGroup)
            return UserDefaults.standard.bool(forKey: SharedAppValues.UserDefaults.areNotificationsEnabled)
        }
        set {
            withMutation(keyPath: \.trackedGroup) {
                UserDefaults.standard.set(newValue, forKey: SharedAppValues.UserDefaults.areNotificationsEnabled)
            }
            if newValue {
                Task { try? await scheduleUpcomingLessons() }
            } else {
                cancelAll()
            }
        }
    }

    
    var trackedGroup: NURE.Group.ID? {
        get {
            access(keyPath: \.trackedGroup)
            return UserDefaults.standard.integer(forKey: SharedAppValues.UserDefaults.trackedGroupId)
        }
        set {
            withMutation(keyPath: \.trackedGroup) {
                UserDefaults.standard.setValue(newValue, forKey: SharedAppValues.UserDefaults.trackedGroupId)
            }
            Task { try? await scheduleUpcomingLessons() }
        }
    }

    init(manager: NUREManager) {
        self.manager = manager
    }

    // MARK: - Authorization
    func requestAuthorization() async throws {
        let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
        guard granted else { throw AuthorizationError.denied }
    }
    
    func areNotificationsAuthorized() async -> Bool {
        let settings = await notificationCenter.notificationSettings()
        return settings.authorizationStatus == .authorized
    }

    // MARK: - Scheduling
    func scheduleUpcomingLessons() async throws {
        try await requestAuthorization()
        guard let manager = manager else { return }
        guard let groupID = trackedGroup else { cancelAll(); return } // Bail if no group selected

        try await manager.getEntries(for: groupID)

        // Get entries for the tracked group
        let entries = manager.schedules[groupID]?.entries ?? []

        // Keep only next 64 upcoming lessons
        let nextEntries = entries
            .filter { $0.startedAtDate > Date() }
            .sorted { $0.startedAtDate < $1.startedAtDate }
            .prefix(64)

        cancelAll()

        for entry in nextEntries {
            let content = UNMutableNotificationContent()
            content.title = entry.subject.brief
            content.body = "\(entry.startedAtDate.formatted(.dateTime.hour().minute())) - \(entry.endedAtDate.formatted(.dateTime.hour().minute()))."
            content.sound = .default

            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: entry.startedAtDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

            let request = UNNotificationRequest(
                identifier: "lesson-\(entry.id)",
                content: content,
                trigger: trigger
            )
            do {
                print("add")
                try await notificationCenter.add(request)
            } catch {
                print(error)
            }
        }
    }

    private func rescheduleForTrackedGroup() async {
        do {
            try await scheduleUpcomingLessons()
        } catch {
            print("Failed to reschedule notifications for tracked group: \(error)")
        }
    }

    func cancelAll() {
        notificationCenter.removeAllPendingNotificationRequests()
    }

    // MARK: - Self-Healing Check
    func ensureUpToDate() async {
        let requests = await notificationCenter.pendingNotificationRequests()
        let latestDate = requests
            .compactMap { ($0.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() }
            .max()

        if let latest = latestDate,
           latest < Date().addingTimeInterval(3 * 24 * 60 * 60) {
            try? await scheduleUpcomingLessons()
        }
    }

    // MARK: - Background Tasks
    func registerBackgroundTaskHandler() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: backgroundTaskId, using: nil) { task in
            guard let refreshTask = task as? BGAppRefreshTask else { return }

            self.scheduleBackgroundRefresh()

            refreshTask.expirationHandler = {
                refreshTask.setTaskCompleted(success: false)
            }

            Task {
                try? await self.scheduleUpcomingLessons()
                refreshTask.setTaskCompleted(success: true)
            }
        }
    }

    func scheduleBackgroundRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: backgroundTaskId)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 7 * 24 * 60 * 60) // Every week
        try? BGTaskScheduler.shared.submit(request)
    }
}

enum AuthorizationError: Error {
    case denied
}
