//
//  MockNUREManager.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import Foundation

final class MockNUREManager: NUREManager {
    func getGroups() async throws -> [NURE.Group] {
        let url = Bundle.main.url(forResource: "groups", withExtension: "json")!
        let data = try Data(contentsOf: url)
        
        let decoded = try JSONDecoder().decode(Response<NURE.Group>.self, from: data)
        
        return decoded.data
    }
    
    func getEntries(for groupIdentifier: NURE.Group.ID) async throws -> [NURE.ScheduleEntry] {
        let url = Bundle.main.url(forResource: "schedule", withExtension: "json")!
        let data = try Data(contentsOf: url)
        
        let decoded = try JSONDecoder().decode(Response<NURE.ScheduleEntry>.self, from: data)
        
        return decoded.data
    }
}
