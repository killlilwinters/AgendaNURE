//
//  CachesManager.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import Foundation

protocol CachesManager {
    func load<T: Codable>(for key: String) -> T?
    func save<T: Codable>(_ object: T, for key: String)
    func clear(for key: String)
    func clearAll()
}
