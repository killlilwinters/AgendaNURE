//
//  ScheduleEntry.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

extension NURE {
    struct ScheduleEntry: Codable, Identifiable, Equatable, Hashable {
        
        enum CodingKeys: String, CodingKey {
            case id, startedAt, endedAt, type, auditorium, numberPair, subject, groups, teachers
        }
        
        struct Auditorium: Codable, Identifiable, Equatable, Hashable {
            let id: Int
            let name: String
        }
        
        enum EntryType: String, Codable {
            case lecture = "Лк"
            case practical = "Пз"
            case laboratory = "Лб"
            case consultation = "Конс"
            
            var color: Color {
                switch self {
                case .lecture: .orange
                case .practical: .green
                case .laboratory: .purple
                case .consultation: .blue
                }
            }
        }
        
        let id: Int
        let startedAt: Int
        let endedAt: Int
        let type: EntryType
        let auditorium: Auditorium
        let numberPair: Int
        let subject: Subject
        let groups: [Group]
        let teachers: [Teacher]
        
        var startedAtDate: Date { Date(timeIntervalSince1970: TimeInterval(startedAt)) }
        var endedAtDate: Date { Date(timeIntervalSince1970: TimeInterval(endedAt)) }
        
        // Helper properties
        var isDummy = false
        
        init(
            id: Int,
            startedAt: Int,
            endedAt: Int,
            type: String,
            auditorium: Auditorium,
            numberPair: Int,
            subject: Subject,
            groups: [Group],
            teachers: [Teacher],
            isDummy: Bool = false
        ) {
            self.id = id
            self.startedAt = startedAt
            self.endedAt = endedAt
            self.type = EntryType(rawValue: type) ?? .lecture
            self.auditorium = auditorium
            self.numberPair = numberPair
            self.subject = subject
            self.groups = groups
            self.teachers = teachers
            self.isDummy = isDummy
        }
    }
}

extension NURE.ScheduleEntry {
    static let dummy = NURE.ScheduleEntry(
        id: Int.random(in: 0..<Int.max),
        startedAt: .zero,
        endedAt: .zero,
        type: String(),
        auditorium: .init(id: .zero, name: String()),
        numberPair: .zero,
        subject: .init(id: .zero, title: String(), brief: String()),
        groups: [],
        teachers: [],
        isDummy: true
    )
}
