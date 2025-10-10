//
//  LessonNotificationScheduler.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 10.10.2025.
//

import SwiftUI

protocol LessonNotificationScheduler: AnyObject & Observable {
    var areNotificationsEnabled: Bool { get set }
    var trackedGroup: NURE.Group.ID? { get set }

    func requestAuthorization() async throws
    func areNotificationsAuthorized() async -> Bool
    func scheduleUpcomingLessons() async throws
    func cancelAll()
    func ensureUpToDate() async
    
    // MARK: - Background Tasks
    func registerBackgroundTaskHandler()
    func scheduleInitialBackgroundTaskIfNeeded() async
}
