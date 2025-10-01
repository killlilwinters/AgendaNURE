//
//  Group.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

extension NURE {
    struct Group: Codable, Identifiable, Equatable, Hashable {
        let id: Int
        let name: String
        let directionID, specialityID: Int?
        
        enum CodingKeys: String, CodingKey {
            case id, name
            case directionID
            case specialityID
        }
    }
}
