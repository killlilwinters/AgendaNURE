//
//  Subject.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

extension NURE {
    struct Subject: Codable, Identifiable, Equatable, Hashable {
        let id: Int
        let title, brief: String
    }
}
