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
    
    func links(for subjectId: Int, type: String) -> [LessonLink] {
        let shared = LiveLessonLinksManager.sharedType
        let predicate = #Predicate<LessonLink> { link in
            link.subjectId == subjectId && (link.type == type || link.type == shared)
        }
        let descriptor = FetchDescriptor<LessonLink>(predicate: predicate)
        return (try? context.fetch(descriptor)) ?? []
    }
    
    func allLinks(for subjectId: Int) -> [String: [LessonLink]] {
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
    static var sharedType: String = "Shared"
    func links(for subjectId: Int, type: String) -> [LessonLink] { [] }
    func allLinks(for subjectId: Int) -> [String: [LessonLink]] { [:] }
    func addLink(_ link: LessonLink) throws {}
    func removeLink(_ link: LessonLink) throws {}
    func updateLink() throws {}
}
