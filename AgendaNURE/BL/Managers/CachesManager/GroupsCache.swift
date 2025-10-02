//
//  GroupsCache.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import Foundation

struct GroupsCache: Codable {
    let groups: [NURE.Group]
    let fetchedAt: Date
}
