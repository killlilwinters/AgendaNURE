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
    var type: String
    var title: String
    var url: String
    
    init(id: UUID = UUID(), subjectId: Int, type: String, title: String, url: String) {
        self.id = id
        self.subjectId = subjectId
        self.type = type
        self.title = title
        self.url = url
    }
}
