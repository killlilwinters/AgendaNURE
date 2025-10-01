//
//  Teacher.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

extension NURE {
    struct Teacher: Codable, Identifiable, Equatable, Hashable {
        let id: Int
        let fullName, shortName: String
    }
}
