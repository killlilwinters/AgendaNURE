//
//  NUREManagerProtocol.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

protocol NUREManager: AnyObject {
    func getGroups() async throws -> [NURE.Group]
    func getEntries(for groupIdentifier: NURE.Group.ID) async throws -> [NURE.ScheduleEntry]
}
