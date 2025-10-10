//
//  MockLessonNotificationScheduler.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 10.10.2025.
//

import Foundation
import SwiftUI

@Observable
final class MockLessonNotificationScheduler: LessonNotificationScheduler {

    private var _areNotificationsEnabled: Bool = false
    var areNotificationsEnabled: Bool {
        get {
            access(keyPath: \.areNotificationsEnabled)
            return _areNotificationsEnabled
        }
        set {
            withMutation(keyPath: \.areNotificationsEnabled) {
                _areNotificationsEnabled = newValue
            }
            print("Mock: areNotificationsEnabled set to \(newValue)")
        }
    }
    
    private var _trackedGroup: NURE.Group.ID?
    var trackedGroup: NURE.Group.ID? {
        get {
            access(keyPath: \.trackedGroup)
            return _trackedGroup
        }
        set {
            withMutation(keyPath: \.trackedGroup) {
                _trackedGroup = newValue
            }
            if let group = newValue {
                print("Mock: tracked group set to \(group)")
                Task { try? await scheduleUpcomingLessons() }
            } else {
                print("Mock: tracked group cleared")
            }
        }
    }

    private(set) var didScheduleLessons = false
    private(set) var didCancelAll = false
    private(set) var didEnsureUpToDate = false
    private(set) var didRegisterBackgroundTask = false
    private(set) var didScheduleInitialTask = false

    func requestAuthorization() async throws {
        print("Mock: requestAuthorization called")
    }
    
    func areNotificationsAuthorized() async -> Bool {
        return true
    }

    func scheduleUpcomingLessons() async throws {
        didScheduleLessons = true
        print("Mock: scheduleUpcomingLessons called")
    }

    func cancelAll() {
        didCancelAll = true
        print("Mock: cancelAll called")
    }

    func ensureUpToDate() async {
        didEnsureUpToDate = true
        print("Mock: ensureUpToDate called")
    }

    func registerBackgroundTaskHandler() {
        didRegisterBackgroundTask = true
        print("Mock: registerBackgroundTaskHandler called")
    }
    
    func scheduleInitialBackgroundTaskIfNeeded() async {
        didScheduleInitialTask = true
        print("Mock: scheduleInitialBackgroundTaskIfNeeded called")
    }
}
