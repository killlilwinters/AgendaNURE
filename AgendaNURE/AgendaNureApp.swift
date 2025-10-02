//
//  AgendaNUREApp.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

@main
struct AgendaNUREApp: App {
    @State private var nureManager = MockNUREManager()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.nureManager, nureManager)
        }
    }
}
struct NUREManagerKey: EnvironmentKey {
    // you can also set the real user service as the default value
    static let defaultValue: any NUREManager = MockNUREManager()
}

extension EnvironmentValues {
    var nureManager: any NUREManager {
        get { self[NUREManagerKey.self] }
        set { self[NUREManagerKey.self] = newValue }
    }
}
