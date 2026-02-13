//
//  LiveLessonLinksManager.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import Foundation
import Observation

@Observable
final class LiveLessonLinksManager: LessonLinksManager {
    private let cache: any CachesManager
    private let cacheKey = "user_lesson_links"
    
    // Key format: "subjectID_type"
    private var linksMap: [String: [LessonLink]] = [:]
    
    init(cache: any CachesManager = FileCachesManager()) {
        self.cache = cache
        loadLinks()
    }
    
    private func loadLinks() {
        if let loaded: [String: [LessonLink]] = try? cache.load(for: cacheKey) {
            self.linksMap = loaded
        }
    }
    
    private func saveLinks() {
        try? cache.save(linksMap, for: cacheKey)
    }
    
    private func key(for subjectId: Int, type: String) -> String {
        "\(subjectId)_\(type)"
    }
    
    func links(for subjectId: Int, type: String) -> [LessonLink] {
        let specificLinks = linksMap[key(for: subjectId, type: type)] ?? []
        let sharedLinks = linksMap[key(for: subjectId, type: LiveLessonLinksManager.sharedType)] ?? []
        return specificLinks + sharedLinks
    }
    
    func allLinks(for subjectId: Int) -> [String: [LessonLink]] {
        var result: [String: [LessonLink]] = [:]
        let prefix = "\(subjectId)_"
        for (key, links) in linksMap where key.hasPrefix(prefix) && !links.isEmpty {
            let type = String(key.dropFirst(prefix.count))
            result[type] = links
        }
        return result
    }
    
    func addLink(_ link: LessonLink, for subjectId: Int, type: String) throws {
        let k = key(for: subjectId, type: type)
        var currentLinks = linksMap[k] ?? []
        currentLinks.append(link)
        linksMap[k] = currentLinks
        saveLinks()
    }
    
    func removeLink(_ link: LessonLink, for subjectId: Int, type: String) throws {
        let k = key(for: subjectId, type: type)
        var currentLinks = linksMap[k] ?? []
        currentLinks.removeAll { $0.id == link.id }
        
        if currentLinks.isEmpty {
            linksMap.removeValue(forKey: k)
        } else {
            linksMap[k] = currentLinks
        }
        
        saveLinks()
    }
    
    func updateLink(_ link: LessonLink, for subjectId: Int, type: String) throws {
        let k = key(for: subjectId, type: type)
        var currentLinks = linksMap[k] ?? []
        if let index = currentLinks.firstIndex(where: { $0.id == link.id }) {
            currentLinks[index] = link
            
            if currentLinks.isEmpty {
                linksMap.removeValue(forKey: k)
            } else {
                linksMap[k] = currentLinks
            }
            
            saveLinks()
        }
    }
}

final class MockLessonLinksManager: LessonLinksManager {
    static var sharedType: String = "Shared"
    func links(for subjectId: Int, type: String) -> [LessonLink] { [] }
    func allLinks(for subjectId: Int) -> [String: [LessonLink]] { [:] }
    func addLink(_ link: LessonLink, for subjectId: Int, type: String) throws {}
    func removeLink(_ link: LessonLink, for subjectId: Int, type: String) throws {}
    func updateLink(_ link: LessonLink, for subjectId: Int, type: String) throws {}
}
