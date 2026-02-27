//
//  LiveCalendarEventManager.swift
//  AgendaNURE
//
//  Created by Antigravity on 27.02.2026.
//

import EventKit
import Observation
import Foundation
import UIKit

@Observable
final class LiveCalendarEventManager: CalendarEventManager {

    // MARK: - Public State

    var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: SharedAppValues.UserDefaults.notificationsEnabled)
        }
    }

    var selectedGroupID: NURE.Group.ID? {
        didSet {
            if let id = selectedGroupID {
                UserDefaults.standard.set(id, forKey: SharedAppValues.UserDefaults.notificationGroupID)
            } else {
                UserDefaults.standard.removeObject(forKey: SharedAppValues.UserDefaults.notificationGroupID)
            }
        }
    }

    var alarmOffset: AlarmOffset {
        didSet {
            UserDefaults.standard.set(alarmOffset.rawValue, forKey: SharedAppValues.UserDefaults.notificationAlarmOffset)
        }
    }

    var authorizationStatus: EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }

    // MARK: - Private

    private let eventStore = EKEventStore()
    private static let calendarTitle = "AgendaNURE"

    /// Mapping of ScheduleEntry.id → EKEvent.eventIdentifier for selective diffing.
    @ObservationIgnored
    private var eventIdentifiers: [Int: String] {
        didSet { persistEventIdentifiers() }
    }

    // MARK: - Init

    init() {
        self.isEnabled = UserDefaults.standard.bool(forKey: SharedAppValues.UserDefaults.notificationsEnabled)

        let rawGroupID = UserDefaults.standard.integer(forKey: SharedAppValues.UserDefaults.notificationGroupID)
        self.selectedGroupID = rawGroupID != 0 ? rawGroupID : nil

        let rawOffset = UserDefaults.standard.integer(forKey: SharedAppValues.UserDefaults.notificationAlarmOffset)
        self.alarmOffset = AlarmOffset(rawValue: rawOffset) ?? .atStartTime

        self.eventIdentifiers = Self.loadEventIdentifiers()
    }

    // MARK: - Public Methods

    func requestAccess() async -> Bool {
        do {
            return try await eventStore.requestFullAccessToEvents()
        } catch {
            return false
        }
    }

    func syncEvents(for schedule: Schedule) async {
        guard isEnabled else { return }

        let status = authorizationStatus
        let hasAccess = (status == .fullAccess || status.rawValue == 3)
        
        if !hasAccess {
            // On iOS 17+, even if authorized, status might report as 0 briefly after grant.
            // We proceed if we genuinely believe we should have access.
            if status == .denied || status == .restricted {
                return
            }
        }

        guard let calendar = findOrCreateCalendar() else { return }

        let newEntries = schedule.entries.filter { !$0.isDummy }
        let newEntryIDs = Set(newEntries.map(\.id))

        // 1. Find events to REMOVE (in our mapping but not in new schedule)
        let idsToRemove = eventIdentifiers.keys.filter { !newEntryIDs.contains($0) }
        for entryID in idsToRemove {
            if let eventID = eventIdentifiers[entryID],
               let event = eventStore.event(withIdentifier: eventID) {
                try? eventStore.remove(event, span: .thisEvent, commit: false)
            }
            eventIdentifiers.removeValue(forKey: entryID)
        }

        // 2. Process entries: ADD new or UPDATE existing
        for entry in newEntries {
            if let existingEventID = eventIdentifiers[entry.id],
               let existingEvent = eventStore.event(withIdentifier: existingEventID) {
                // UPDATE: check if anything changed
                let needsUpdate = existingEvent.title != entry.subject.brief
                    || existingEvent.startDate != entry.startedAtDate
                    || existingEvent.endDate != entry.endedAtDate
                    || existingEvent.location != entry.auditorium.name
                    || !alarmMatches(existingEvent)

                if needsUpdate {
                    configureEvent(existingEvent, from: entry, calendar: calendar)
                    try? eventStore.save(existingEvent, span: .thisEvent, commit: false)
                }
            } else {
                // ADD: create a new event
                let event = EKEvent(eventStore: eventStore)
                configureEvent(event, from: entry, calendar: calendar)
                try? eventStore.save(event, span: .thisEvent, commit: false)
                eventIdentifiers[entry.id] = event.eventIdentifier
            }
        }

        // 3. Commit all changes in one batch
        try? eventStore.commit()
    }

    func removeAllEvents() async {
        guard let calendar = findCalendar() else {
            eventIdentifiers.removeAll()
            return
        }

        // Remove all events on the calendar
        let start = Date.distantPast
        let end = Date.distantFuture
        let predicate = eventStore.predicateForEvents(withStart: start, end: end, calendars: [calendar])
        let events = eventStore.events(matching: predicate)

        for event in events {
            try? eventStore.remove(event, span: .thisEvent, commit: false)
        }
        try? eventStore.commit()

        // Remove the calendar itself
        try? eventStore.removeCalendar(calendar, commit: true)

        eventIdentifiers.removeAll()
    }

    // MARK: - Calendar Helpers

    private func findCalendar() -> EKCalendar? {
        eventStore.calendars(for: .event).first { $0.title == Self.calendarTitle }
    }

    private func findOrCreateCalendar() -> EKCalendar? {
        if let existing = findCalendar() {
            return existing
        }

        let calendar = EKCalendar(for: .event, eventStore: eventStore)
        calendar.title = Self.calendarTitle
        calendar.cgColor = UIColor.systemBlue.cgColor

        // Use the default calendar source, or iCloud, or local
        if let defaultSource = eventStore.defaultCalendarForNewEvents?.source {
            calendar.source = defaultSource
        } else if let iCloud = eventStore.sources.first(where: { $0.sourceType == .calDAV }) {
            calendar.source = iCloud
        } else if let local = eventStore.sources.first(where: { $0.sourceType == .local }) {
            calendar.source = local
        } else {
            return nil
        }

        do {
            try eventStore.saveCalendar(calendar, commit: true)
            return calendar
        } catch {
            print("[CalendarEventManager] Failed to create calendar: \(error)")
            return nil
        }
    }

    // MARK: - Event Configuration

    private func configureEvent(_ event: EKEvent, from entry: NURE.ScheduleEntry, calendar: EKCalendar) {
        event.title = entry.subject.brief
        event.startDate = entry.startedAtDate
        event.endDate = entry.endedAtDate
        event.location = entry.auditorium.name
        event.notes = "Type: \(entry.type.rawValue)"
        event.calendar = calendar

        // Set alarm
        event.alarms?.forEach { event.removeAlarm($0) }
        let alarm = EKAlarm(relativeOffset: alarmOffset.alarmOffset)
        event.addAlarm(alarm)
    }

    private func alarmMatches(_ event: EKEvent) -> Bool {
        guard let alarm = event.alarms?.first else { return false }
        return alarm.relativeOffset == alarmOffset.alarmOffset
    }

    // MARK: - Persistence

    private func persistEventIdentifiers() {
        let data = try? JSONEncoder().encode(eventIdentifiers)
        UserDefaults.standard.set(data, forKey: SharedAppValues.UserDefaults.calendarEventIdentifiers)
    }

    private static func loadEventIdentifiers() -> [Int: String] {
        guard let data = UserDefaults.standard.data(forKey: SharedAppValues.UserDefaults.calendarEventIdentifiers),
              let mapping = try? JSONDecoder().decode([Int: String].self, from: data) else {
            return [:]
        }
        return mapping
    }
}
