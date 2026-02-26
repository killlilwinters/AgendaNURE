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
        
        enum EntryType: String, Codable, CaseIterable {
            case shared = "Shared"
            case lecture = "Лк"
            case practical = "Пз"
            case laboratory = "Лб"
            case consultation = "Конс"
            case pass = "Зал"
            case exam = "Екз"
            case termPaper = "КП/КР"
            
            var color: Color {
                switch self {
                case .shared: .orange
                case .lecture: .orange
                case .practical: .green
                case .laboratory: .purple
                case .consultation: .blue
                case .pass: .indigo
                case .exam: .red
                case .termPaper: .brown
                }
            }
            
            var name: LocalizedStringKey {
                switch self {
                case .shared: "Shared"
                case .lecture: "Lecture"
                case .practical: "Practice"
                case .laboratory: "Laboratory"
                case .consultation: "Consultation"
                case .pass: "Pass"
                case .exam: "Exam"
                case .termPaper: "Term Paper"
                }
            }
            
            var systemImage: String {
                switch self {
                case .shared: "link"
                case .lecture: "book.fill"
                case .practical: "pencil.and.ruler.fill"
                case .laboratory: "flask.fill"
                case .consultation: "bubble.left.and.text.bubble.right.fill"
                case .pass: "checkmark.seal.fill"
                case .exam: "doc.text.fill"
                case .termPaper: "doc.richtext.fill"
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
        
        #warning("Init isn't called on decode - make a RemoteScheduleEntry")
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
    
    static let mock = NURE.ScheduleEntry(
        id: 36_890,
        startedAt: 1_765_278_600,
        endedAt: 1_765_284_300,
        type: "Пз",
        auditorium: .init(id: -3, name: "DL"),
        numberPair: 4,
        subject: .init(id: 11_252_162, title: "Finances / Фінанси", brief: "Fin"),
        groups: [
            .init(id: 11_624_675, name: "ЕЕКі-24-1", directionID: nil, specialityID: nil)
        ],
        teachers: [
            .init(id: 2_372, fullName: "Овсюченко Юрій Вікторович", shortName: "Овсюченко Ю. В.")
        ],
        isDummy: true
    )
}
