//
//  NUREManager.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import Foundation

protocol NUREManager: Observable & AnyObject {
    var groups: [NURE.Group] { get }
    var schedules: [NURE.Group.ID: Schedule] { get }

    func getGroups() async throws
    func getEntries(for groupIdentifier: NURE.Group.ID) async throws
    func forceRefreshEntries(for groupIdentifier: NURE.Group.ID) async throws
    func reset()
}
