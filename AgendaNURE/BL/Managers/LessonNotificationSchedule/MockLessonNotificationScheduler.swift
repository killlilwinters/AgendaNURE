//
//  MockLessonNotificationScheduler.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 10.10.2025.
//

import Foundation
import SwiftUI

/// A mock implementation of LessonNotificationScheduler for previews and testing.
@Observable
final class MockLessonNotificationScheduler: LessonNotificationScheduler {

    // MARK: - Notifications enabled
    private var _areNotificationsEnabled: Bool = false
    var areNotificationsEnabled: Bool {
        get { _areNotificationsEnabled }
        set {
            _areNotificationsEnabled = newValue
            print("Mock: areNotificationsEnabled set to \(newValue)")
            
            if newValue {
                Task { try? await scheduleUpcomingLessons() }
            } else {
                cancelAll()
            }
        }
    }
    
    // MARK: - Tracked Group
    var trackedGroup: NURE.Group.ID? {
        didSet {
            if let group = trackedGroup {
                print("Mock: tracked group set to \(group)")
                rescheduleForTrackedGroup()
            } else {
                print("Mock: tracked group cleared")
            }
        }
    }

    private func rescheduleForTrackedGroup() {
        didScheduleLessons = true
        print("Mock: reschedule notifications for tracked group")
    }

    // MARK: - Method Call Tracking
    private(set) var didScheduleLessons = false
    private(set) var didCancelAll = false
    private(set) var didEnsureUpToDate = false
    private(set) var didScheduleBackgroundRefresh = false

    // MARK: - Protocol Methods
    func requestAuthorization() async throws {
        print("Mock: requestAuthorization called")
    }
    
    func areNotificationsAuthorized() async -> Bool {
        true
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

    func scheduleBackgroundRefresh() {
        didScheduleBackgroundRefresh = true
        print("Mock: scheduleBackgroundRefresh called")
    }
}
