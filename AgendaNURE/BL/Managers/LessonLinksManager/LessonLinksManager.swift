//
//  LessonLinksManager.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import Foundation

protocol LessonLinksManager {
    func links(for subjectId: Int, type: String) -> [LessonLink]
    func addLink(_ link: LessonLink, for subjectId: Int, type: String) throws
    func removeLink(_ link: LessonLink, for subjectId: Int, type: String) throws
    func updateLink(_ link: LessonLink, for subjectId: Int, type: String) throws
}
