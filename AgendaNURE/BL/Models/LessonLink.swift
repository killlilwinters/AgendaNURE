//
//  LessonLink.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import Foundation

struct LessonLink: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var url: String
}
