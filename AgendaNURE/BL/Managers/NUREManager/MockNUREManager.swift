//
//  MockNUREManager.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import Foundation
import Observation

@Observable
final class MockNUREManager: NUREManager {
    var groups: [NURE.Group] = []
    var schedules: [NURE.Group.ID: Schedule] = [:]
    
    /// Set this to true to test error states in your views.
    var shouldThrowError = false

    func getGroups() async throws {
        if shouldThrowError {
            throw NUREError.noDataFound
        }
    
        guard let url = Bundle.main.url(forResource: "groups", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(Response<NURE.Group>.self, from: data) else {
            return
        }
        self.groups = decoded.data
    }

    func getEntries(for groupIdentifier: NURE.Group.ID) async throws {
        if shouldThrowError {
            throw NUREError.networkError(URLError(.notConnectedToInternet))
        }

        guard let url = Bundle.main.url(forResource: "schedule", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(Response<NURE.ScheduleEntry>.self, from: data) else {
            return
        }
        self.schedules[groupIdentifier] = Schedule(groupId: groupIdentifier, entries: decoded.data, fetchedAt: Date())
    }
    
    func reset() {
        self.groups = []
        self.schedules = [:]
    }

    func forceRefreshEntries(for groupIdentifier: NURE.Group.ID) async throws {
        try await getEntries(for: groupIdentifier)
    }
}
