//
//  AgendaNUREApp.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI
import SwiftData

@main
struct AgendaNUREApp: App {
    @State private var nextEventTracker: LiveNextEventTracker
    @State private var nureManager: LiveNUREManager
    @State private var cachesManager: FileCachesManager
    @State private var lessonLinksManager: LiveLessonLinksManager
    @State private var calendarEventManager: LiveCalendarEventManager
    let container: ModelContainer
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.nureManager, nureManager)
                .environment(\.cachesManager, cachesManager)
                .environment(\.lessonLinksManager, lessonLinksManager)
                .environment(\.calendarEventManager, calendarEventManager)
        }
    }
    
    init() {
        let cachesManager = FileCachesManager()
        let nureManager = LiveNUREManager(cache: cachesManager)
        let nextEventTracker = LiveNextEventTracker()
        
        let container = try! ModelContainer(for: LessonLink.self)
        self.container = container
        
        let lessonLinksManager = LiveLessonLinksManager(context: container.mainContext)
        let calendarEventManager = LiveCalendarEventManager()
        
        self.nextEventTracker = nextEventTracker
        self.nureManager = nureManager
        self.cachesManager = cachesManager
        self.lessonLinksManager = lessonLinksManager
        self.calendarEventManager = calendarEventManager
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

struct LessonLinksManagerKey: EnvironmentKey {
    static let defaultValue: any LessonLinksManager = MockLessonLinksManager()
}

struct CalendarEventManagerKey: EnvironmentKey {
    static let defaultValue: any CalendarEventManager = LiveCalendarEventManager()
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
    var lessonLinksManager: any LessonLinksManager {
        get { self[LessonLinksManagerKey.self] }
        set { self[LessonLinksManagerKey.self] = newValue }
    }
    var calendarEventManager: any CalendarEventManager {
        get { self[CalendarEventManagerKey.self] }
        set { self[CalendarEventManagerKey.self] = newValue }
    }
}
