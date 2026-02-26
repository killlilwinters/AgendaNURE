//
//  LessonLink.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import Foundation
import SwiftData

@Model
final class LessonLink {
    var id: UUID = UUID()
    var subjectId: Int
    var typeRawValue: String
    var title: String
    var url: String
    
    @Transient
    var type: NURE.ScheduleEntry.EntryType {
        get { NURE.ScheduleEntry.EntryType(rawValue: typeRawValue) ?? .shared }
        set { typeRawValue = newValue.rawValue }
    }
    
    init(id: UUID = UUID(), subjectId: Int, type: NURE.ScheduleEntry.EntryType, title: String, url: String) {
        self.id = id
        self.subjectId = subjectId
        self.typeRawValue = type.rawValue
        self.title = title
        self.url = url
    }
}
