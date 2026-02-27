//
//  CalendarEventManager.swift
//  AgendaNURE
//
//  Created by Antigravity on 27.02.2026.
//

import EventKit
import SwiftUI

/// Alarm offset options for calendar event reminders.
enum AlarmOffset: Int, CaseIterable, Identifiable, Codable {
    case fiveMinutesBefore = -300  // -5 * 60
    case fourMinutesBefore = -240
    case threeMinutesBefore = -180
    case twoMinutesBefore = -120
    case oneMinuteBefore = -60
    case atStartTime = 0
    case oneMinuteAfter = 60
    case twoMinutesAfter = 120
    case threeMinutesAfter = 180
    case fourMinutesAfter = 240
    case fiveMinutesAfter = 300

    var id: Int { rawValue }

    var label: LocalizedStringKey {
        switch self {
        case .fiveMinutesBefore: "5 min before"
        case .fourMinutesBefore: "4 min before"
        case .threeMinutesBefore: "3 min before"
        case .twoMinutesBefore: "2 min before"
        case .oneMinuteBefore: "1 min before"
        case .atStartTime: "At start time"
        case .oneMinuteAfter: "1 min after"
        case .twoMinutesAfter: "2 min after"
        case .threeMinutesAfter: "3 min after"
        case .fourMinutesAfter: "4 min after"
        case .fiveMinutesAfter: "5 min after"
        }
    }

    /// EKAlarm offset in seconds (negative = before event).
    var alarmOffset: TimeInterval {
        TimeInterval(rawValue)
    }
}

/// Protocol for managing calendar events for schedule entries.
protocol CalendarEventManager: Observable, AnyObject {
    /// Whether calendar notifications are enabled by the user.
    var isEnabled: Bool { get set }

    /// The group ID whose schedule should be synced to calendar.
    var selectedGroupID: NURE.Group.ID? { get set }

    /// The alarm offset for calendar event reminders.
    var alarmOffset: AlarmOffset { get set }

    /// Current EventKit authorization status.
    var authorizationStatus: EKAuthorizationStatus { get }

    /// Request full access to the user's calendar.
    /// Returns `true` if access was granted.
    func requestAccess() async -> Bool

    /// Sync calendar events with the given schedule.
    /// Uses a selective diff algorithm to add/remove/update events.
    func syncEvents(for schedule: Schedule) async

    /// Remove all events created by this app from the calendar.
    func removeAllEvents() async
}
