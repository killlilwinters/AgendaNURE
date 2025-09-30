//
//  ScheduleEntry.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

extension NURE {
    struct ScheduleEntry: Codable, Identifiable, Equatable {
        
        struct Auditorium: Codable, Identifiable, Equatable {
            let id: Int
            let name: String
        }
        
        let id, startedAt, endedAt: Int
        let type: String
        let auditorium: Auditorium
        let numberPair: Int
        let subject: Subject
        let groups: [Group]
        let teachers: [Teacher]
    }
}
