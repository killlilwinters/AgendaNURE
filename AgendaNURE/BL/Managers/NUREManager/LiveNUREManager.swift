//
//  LiveNUREManager.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import Foundation
import Observation

@Observable
final class LiveNUREManager: NUREManager {
    private let baseURL = URL(string: "https://sh.mindenit.org/api")!
    private let network: NetworkManager
    
    private let cache: any CachesManager
    private let ttl: TimeInterval = 24 * 60 * 60 // 1 day

    private(set) var groups: [NURE.Group] = []
    private(set) var schedules: [NURE.Group.ID: Schedule] = [:]

    init(network: NetworkManager = LiveNetworkManager(),
         cache: CachesManager = FileCachesManager()) {
        self.network = network
        self.cache = cache

        // Load initial data from cache on startup.
        // This operation is silent and doesn't throw.
        Task {
            self.groups = (try? getCachedGroups()?.groups) ?? []
        }
    }

    // MARK: - Groups
    func getGroups() async throws {
        // Use cache if it's fresh. This path doesn't throw.
        if let cached = try? getCachedGroups(), !isCacheExpired(cached.fetchedAt) {
            self.groups = cached.groups
            return
        }

        // Otherwise, refresh from network, which can throw.
        try await refreshGroups()
    }

    // MARK: - Schedule Entries
    func getEntries(for groupIdentifier: NURE.Group.ID) async throws {
        // 1. Check in-memory cache
        if let schedule = schedules[groupIdentifier], !isCacheExpired(schedule.fetchedAt) {
            return
        }
        
        // 2. Check disk cache
        if let cachedSchedule: Schedule = try? cache.load(for: "schedule_\(groupIdentifier)"), !isCacheExpired(cachedSchedule.fetchedAt) {
            self.schedules[groupIdentifier] = cachedSchedule
            return
        }

        // 3. Refresh from network, which can throw.
        try await refreshEntries(for: groupIdentifier)
    }
    
    
    // MARK: - Reset
    func reset() {
        self.groups = []
        self.schedules = [:]
    }

    // MARK: - Force Refresh
    func forceRefreshEntries(for groupIdentifier: NURE.Group.ID) async throws {
        try await refreshEntries(for: groupIdentifier)
    }

    // MARK: - Helpers
    private func refreshGroups() async throws {
        let url = baseURL.appendingPathComponent("groups")
        do {
            let fetchedResponse: Response<NURE.Group> = try await network.makeRequest(with: url, method: .get)
            let fetchedGroups = fetchedResponse.data
            let groupCache = GroupsCache(groups: fetchedGroups, fetchedAt: Date())
            try cache.save(groupCache, for: "groups_list")
            self.groups = fetchedGroups
        } catch {
            throw NUREError.networkError(error)
        }
    }

    private func refreshEntries(for groupIdentifier: NURE.Group.ID) async throws {
        let url = baseURL
            .appendingPathComponent("groups")
            .appendingPathComponent(String(groupIdentifier))
            .appendingPathComponent("schedule")

        do {
            let entriesResponse: Response<NURE.ScheduleEntry> = try await network.makeRequest(with: url, method: .get)
            let entries = entriesResponse.data
            let newSchedule = Schedule(groupId: groupIdentifier, entries: entries, fetchedAt: Date())

            if schedules[groupIdentifier] != newSchedule {
                try cache.save(newSchedule, for: "schedule_\(groupIdentifier)")
                self.schedules[groupIdentifier] = newSchedule
            }
        } catch {
            throw NUREError.networkError(error)
        }
    }
    
    private func getCachedGroups() throws -> GroupsCache? {
        return try cache.load(for: "groups_list")
    }
    
    private func isCacheExpired(_ fetchDate: Date) -> Bool {
        return Date().timeIntervalSince(fetchDate) > ttl
    }
}
