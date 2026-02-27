//
//  ScheduleSyncService.swift
//  AgendaNURE
//
//  Created by Antigravity on 27.02.2026.
//

import Foundation

/// Handles syncing calendar events whenever schedules are refetched.
/// Call `syncIfNeeded` after any schedule refresh to keep the notification
/// group's calendar events up to date.
enum ScheduleSyncService {

    /// After a schedule refetch, check if the notification group needs syncing.
    /// - If notifications are enabled and a group is selected, force-refresh
    ///   that group's schedule (if it's not the group we just fetched) and sync events.
    static func syncIfNeeded(
        viewedGroupID: NURE.Group.ID?,
        nureManager: any NUREManager,
        calendarManager: any CalendarEventManager
    ) async {
        guard calendarManager.isEnabled,
              let notifGroupID = calendarManager.selectedGroupID else {
            return
        }

        // If we just loaded a different group, also refresh the notification group
        if notifGroupID != viewedGroupID {
            try? await nureManager.forceRefreshEntries(for: notifGroupID)
        }

        // Sync whatever is now in the cache for the notification group
        if let schedule = nureManager.schedules[notifGroupID] {
            await calendarManager.syncEvents(for: schedule)
        }
    }

    /// Force-fetch and sync a specific group.
    /// Used when the user selects a new notification group whose schedule
    /// may not be cached yet.
    static func fetchAndSync(
        groupID: NURE.Group.ID,
        nureManager: any NUREManager,
        calendarManager: any CalendarEventManager
    ) async {
        // Ensure we have the schedule (fetches if not cached)
        try? await nureManager.getEntries(for: groupID)

        if let schedule = nureManager.schedules[groupID] {
            await calendarManager.syncEvents(for: schedule)
        }
    }
}
