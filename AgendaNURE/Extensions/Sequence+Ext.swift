//
//  Sequence+Ext.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 03.10.2025.
//

import Foundation

enum NextEvent {
    case inProgress(entry: NURE.ScheduleEntry, nextDate: Date)
    case waiting(nextEntry: NURE.ScheduleEntry, nextDate: Date)
}

extension Sequence where Element == NURE.ScheduleEntry {
    
    /// Returns the next relevant event based on current date
    func nextEvent(from currentDate: Date = .now) -> NextEvent? {
        let sortedEntries = self.sorted { $0.startedAtDate < $1.startedAtDate }
        
        for entry in sortedEntries {
            if entry.startedAtDate <= currentDate && currentDate <= entry.endedAtDate {
                return .inProgress(entry: entry, nextDate: entry.endedAtDate)
            } else if entry.startedAtDate > currentDate {
                return .waiting(nextEntry: entry, nextDate: entry.startedAtDate)
            }
        }
        
        return nil
    }
}

