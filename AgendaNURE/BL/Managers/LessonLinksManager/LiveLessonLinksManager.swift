//
//  LiveLessonLinksManager.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import Foundation
import SwiftData

final class LiveLessonLinksManager: LessonLinksManager {
    private let context: ModelContext
    
    @MainActor
    init(context: ModelContext) {
        self.context = context
    }
    
    func links(for subjectId: Int, type: NURE.ScheduleEntry.EntryType) -> [LessonLink] {
        let typeVal = type.rawValue
        let sharedVal = NURE.ScheduleEntry.EntryType.shared.rawValue
        let predicate = #Predicate<LessonLink> { link in
            link.subjectId == subjectId && (link.typeRawValue == typeVal || link.typeRawValue == sharedVal)
        }
        let descriptor = FetchDescriptor<LessonLink>(predicate: predicate)
        return (try? context.fetch(descriptor)) ?? []
    }
    
    func allLinks(for subjectId: Int) -> [NURE.ScheduleEntry.EntryType: [LessonLink]] {
        let predicate = #Predicate<LessonLink> { link in
            link.subjectId == subjectId
        }
        let descriptor = FetchDescriptor<LessonLink>(predicate: predicate)
        let fetchedLinks = (try? context.fetch(descriptor)) ?? []
        return Dictionary(grouping: fetchedLinks, by: \.type)
    }
    
    func addLink(_ link: LessonLink) throws {
        context.insert(link)
        try context.save()
    }
    
    func removeLink(_ link: LessonLink) throws {
        context.delete(link)
        try context.save()
    }
    
    func updateLink() throws {
        // Models are classes; updating their properties and saving the context is enough.
        try context.save()
    }
}

final class MockLessonLinksManager: LessonLinksManager {
    func links(for subjectId: Int, type: NURE.ScheduleEntry.EntryType) -> [LessonLink] { [] }
    func allLinks(for subjectId: Int) -> [NURE.ScheduleEntry.EntryType: [LessonLink]] { [:] }
    func addLink(_ link: LessonLink) throws {}
    func removeLink(_ link: LessonLink) throws {}
    func updateLink() throws {}
}
