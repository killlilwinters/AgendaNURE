//
//  Schedule.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import Foundation

struct Schedule: Codable, Equatable {
    let groupId: NURE.Group.ID
    let entries: [NURE.ScheduleEntry]
    let fetchedAt: Date
    
    static func == (lhs: Schedule, rhs: Schedule) -> Bool {
        return lhs.entries == rhs.entries
    }
}
