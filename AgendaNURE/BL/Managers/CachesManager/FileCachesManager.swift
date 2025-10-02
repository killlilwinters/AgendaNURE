//
//  FileCachesManager.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import Foundation

enum FileCachesError: Error {
    case directoryCreationFailed(underlying: Error)
    case fileNotFound(key: String)
    case readFailed(key: String, underlying: Error)
    case decodeFailed(key: String, underlying: Error)
    case encodeFailed(underlying: Error)
    case writeFailed(key: String, underlying: Error)
    case removeFailed(key: String, underlying: Error)
    case clearAllFailed(underlying: Error)
}

final class FileCachesManager: CachesManager {
    private let fileManager: FileManager
    private let directoryURL: URL
    
    init(folderName: String = "NURECache") {
        self.fileManager = FileManager.default
        let cachesDir = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
        self.directoryURL = cachesDir.appendingPathComponent(folderName, isDirectory: true)
    }
    
    private func ensureDirectoryExists() throws {
        if !fileManager.fileExists(atPath: directoryURL.path) {
            do {
                try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            } catch {
                throw FileCachesError.directoryCreationFailed(underlying: error)
            }
        }
    }
    
    func load<T: Codable>(for key: String) throws -> T {
        let fileURL = fileURLForKey(key)
        
        do {
            try ensureDirectoryExists()
            guard fileManager.fileExists(atPath: fileURL.path) else {
                throw FileCachesError.fileNotFound(key: key)
            }
            
            let data = try Data(contentsOf: fileURL)
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw FileCachesError.decodeFailed(key: key, underlying: error)
            }
        } catch {
            throw FileCachesError.readFailed(key: key, underlying: error)
        }
    }
    
    func save<T: Codable>(_ object: T, for key: String) throws {
        let fileURL = fileURLForKey(key)
        do {
            try ensureDirectoryExists()
            let data = try JSONEncoder().encode(object)
            do {
                try data.write(to: fileURL, options: .atomic)
            } catch {
                throw FileCachesError.writeFailed(key: key, underlying: error)
            }
        } catch {
            throw FileCachesError.encodeFailed(underlying: error)
        }
    }
    
    func clear(for key: String) throws {
        let fileURL = fileURLForKey(key)
        guard fileManager.fileExists(atPath: fileURL.path) else {
            throw FileCachesError.fileNotFound(key: key)
        }
        do {
            try fileManager.removeItem(at: fileURL)
        } catch {
            throw FileCachesError.removeFailed(key: key, underlying: error)
        }
    }
    
    func clearAll() throws {
        do {
            try ensureDirectoryExists()
            try fileManager.removeItem(at: directoryURL)
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        } catch {
            throw FileCachesError.clearAllFailed(underlying: error)
        }
    }
    
    // MARK: - Helpers
    private func fileURLForKey(_ key: String) -> URL {
        let safeKey = key.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? key
        return directoryURL.appendingPathComponent("\(safeKey).json")
    }
}
