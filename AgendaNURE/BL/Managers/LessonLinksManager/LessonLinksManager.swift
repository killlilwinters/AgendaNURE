//
//  LessonLinksManager.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import Foundation

protocol LessonLinksManager {
    static var sharedType: String { get }
    
    func links(for subjectId: Int, type: String) -> [LessonLink]
    func allLinks(for subjectId: Int) -> [String: [LessonLink]]
    func addLink(_ link: LessonLink, for subjectId: Int, type: String) throws
    func removeLink(_ link: LessonLink, for subjectId: Int, type: String) throws
    func updateLink(_ link: LessonLink, for subjectId: Int, type: String) throws
}

extension LessonLinksManager {
    static var sharedType: String { "Shared" }
}
