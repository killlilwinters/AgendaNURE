//
//  LessonLinksManager.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import Foundation

protocol LessonLinksManager {
    func links(for subjectId: Int, type: NURE.ScheduleEntry.EntryType) -> [LessonLink]
    func allLinks(for subjectId: Int) -> [NURE.ScheduleEntry.EntryType: [LessonLink]]
    func addLink(_ link: LessonLink) throws
    func removeLink(_ link: LessonLink) throws
    func updateLink() throws
}
