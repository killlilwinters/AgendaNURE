//
//  AgendaNUREApp.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

@main
struct AgendaNUREApp: App {
    @State private var nextEventTracker: NextEventTracker
    @State private var nureManager: LiveNUREManager
    @State private var cachesManager: FileCachesManager
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.nureManager, nureManager)
                .environment(\.cachesManager, cachesManager)
        }
    }
    
    init() {
        let cachesManager = FileCachesManager()
        let nureManager = LiveNUREManager(cache: cachesManager)
        let nextEventTracker = LiveNextEventTracker()
        
        self.nextEventTracker = nextEventTracker
        self.nureManager = nureManager
        self.cachesManager = cachesManager
    }
}
struct NUREManagerKey: EnvironmentKey {
    static let defaultValue: any NUREManager = MockNUREManager()
}

struct CachesManagerKey: EnvironmentKey {
    static let defaultValue: any CachesManager = FileCachesManager()
}

struct NextEventTrackerKey: EnvironmentKey {
    static let defaultValue: any NextEventTracker = LiveNextEventTracker()
}

extension EnvironmentValues {
    var nureManager: any NUREManager {
        get { self[NUREManagerKey.self] }
        set { self[NUREManagerKey.self] = newValue }
    }
    var cachesManager: any CachesManager {
        get { self[CachesManagerKey.self] }
        set { self[CachesManagerKey.self] = newValue }
    }
    var nextEventTracker: any NextEventTracker {
        get { self[NextEventTrackerKey.self] }
        set { self[NextEventTrackerKey.self] = newValue }
    }
}

