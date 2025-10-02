//
//  FileCachesManager.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import Foundation

final class FileCachesManager: CachesManager {
    
    private let fileManager: FileManager
    private let directoryURL: URL
    
    init(folderName: String = "NURECache") {
        self.fileManager = FileManager.default
        let cachesDir = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
        self.directoryURL = cachesDir.appendingPathComponent(folderName, isDirectory: true)
        
        if !fileManager.fileExists(atPath: directoryURL.path) {
            try? fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
    }
    
    func load<T: Codable>(for key: String) -> T? {
        let fileURL = fileURLForKey(key)
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        
        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("Failed to load cache for key \(key): \(error)")
            return nil
        }
    }
    
    func save<T: Codable>(_ object: T, for key: String) {
        let fileURL = fileURLForKey(key)
        do {
            let data = try JSONEncoder().encode(object)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("Failed to save cache for key \(key): \(error)")
        }
    }
    
    func clear(for key: String) {
        let fileURL = fileURLForKey(key)
        try? fileManager.removeItem(at: fileURL)
    }
    
    func clearAll() {
        try? fileManager.removeItem(at: directoryURL)
        try? fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }
    
    // MARK: - Helpers
    private func fileURLForKey(_ key: String) -> URL {
        let safeKey = key.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? key
        return directoryURL.appendingPathComponent("\(safeKey).json")
    }
}
