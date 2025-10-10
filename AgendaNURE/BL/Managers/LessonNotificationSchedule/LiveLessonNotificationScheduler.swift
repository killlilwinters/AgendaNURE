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
    private var manager: NUREManager
    
    private static var isBackgroundTaskHandlerRegistered = false
    private var isSchedulingInProgress = false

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
        let isAuthorized = await areNotificationsAuthorized()
        guard isAuthorized else {
            throw AuthorizationError.denied
        }
        guard let groupID = trackedGroup else { cancelAll(); return }

        try await manager.getEntries(for: groupID)

        let entries = manager.schedules[groupID]?.entries ?? []

        let nextEntries = entries
            .filter { $0.startedAtDate > Date() }
            .sorted { $0.startedAtDate < $1.startedAtDate }
            .prefix(64)

        cancelAll()

        for entry in nextEntries {
            let content = UNMutableNotificationContent()
            content.title = entry.type.emoji + " " + entry.subject.brief
            content.body = "\(entry.startedAtDate.formatted(.dateTime.hour().minute())) - \(entry.endedAtDate.formatted(.dateTime.hour().minute()))"
            content.sound = .default

            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: entry.startedAtDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

            let request = UNNotificationRequest(
                identifier: "lesson-\(entry.id)",
                content: content,
                trigger: trigger
            )
            do {
                try await notificationCenter.add(request)
            } catch {
                print("Error scheduling notification for lesson \(entry.id): \(error)")
            }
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
        guard !Self.isBackgroundTaskHandlerRegistered else { return }
        
        Self.isBackgroundTaskHandlerRegistered = true
        
        BGTaskScheduler.shared.register(forTaskWithIdentifier: backgroundTaskId, using: nil) { task in
            guard let refreshTask = task as? BGAppRefreshTask else { return }

            self.scheduleBackgroundRefresh()

            refreshTask.expirationHandler = {
                refreshTask.setTaskCompleted(success: false)
            }

            Task {
                do {
                    try await self.scheduleUpcomingLessons()
                    refreshTask.setTaskCompleted(success: true)
                } catch {
                    refreshTask.setTaskCompleted(success: false)
                }
            }
        }
    }

    func scheduleInitialBackgroundTaskIfNeeded() async {
        guard !isSchedulingInProgress else { return }
        isSchedulingInProgress = true
        defer { isSchedulingInProgress = false }
        
        let pendingRequests = await BGTaskScheduler.shared.pendingTaskRequests()
        
        if !pendingRequests.contains(where: { $0.identifier == backgroundTaskId }) {
            print("No pending background task found. Scheduling a new one.")
            scheduleBackgroundRefresh()
        }
    }
    
    private func scheduleBackgroundRefresh() {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: backgroundTaskId)
        
        let request = BGAppRefreshTaskRequest(identifier: backgroundTaskId)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 7 * 24 * 60 * 60) // 7 days - one week
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("Background task scheduled successfully")
        } catch {
            print("Failed to schedule background task: \(error)")
        }
    }
}

enum AuthorizationError: Error {
    case denied
}
