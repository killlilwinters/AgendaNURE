//
//  AgendaNUREApp.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

@main
struct AgendaNUREApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}

extension EnvironmentValues {
    @Entry var nureManager: NUREManager = MockNUREManager()
}
