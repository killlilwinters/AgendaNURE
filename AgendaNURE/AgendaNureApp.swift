//
//  AgendaNUREApp.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI
import UserNotifications

@main
struct AgendaNUREApp: App {
    @State private var nextEventTracker: NextEventTracker
    @State private var nureManager: NUREManager
    @State private var cachesManager: CachesManager
    @State private var lessonScheduler: LessonNotificationScheduler

    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.nureManager, nureManager)
                .environment(\.cachesManager, cachesManager)
                .environment(\.nextEventTracker, nextEventTracker)
                .environment(\.lessonScheduler, lessonScheduler)
                .onAppear {
                    Task {
                        await lessonScheduler.ensureUpToDate()
                    }
                }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .background {
                Task {
                    await lessonScheduler.scheduleInitialBackgroundTaskIfNeeded()
                }
            }
        }
    }

    init() {
        let cachesManager = FileCachesManager()
        let nureManager = LiveNUREManager(cache: cachesManager)
        let nextEventTracker = LiveNextEventTracker()
        let lessonScheduler = LiveLessonNotificationScheduler(manager: nureManager)

        self._cachesManager = State(initialValue: cachesManager)
        self._nureManager = State(initialValue: nureManager)
        self._nextEventTracker = State(initialValue: nextEventTracker)
        self._lessonScheduler = State(initialValue: lessonScheduler)

        lessonScheduler.registerBackgroundTaskHandler()
        
        #if DEBUG
        printScheduledNotifications()
        #endif
    }
    
    #if DEBUG
    func printScheduledNotifications() {
        print("Run")
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            for (idx, request) in requests.enumerated() {
                print("#\(idx + 1)")
                print("Identifier: \(request.identifier)")
                print("Title: \(request.content.title)")
                print("Content: \(request.content.body)")
                if let trigger = request.trigger as? UNCalendarNotificationTrigger {
                    print("Next trigger date: \(trigger.nextTriggerDate() ?? Date())")
                } else {
                    print("Trigger: \(String(describing: request.trigger))")
                }
            }
        }
    }
    #endif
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

struct LessonNotificationSchedulerKey: EnvironmentKey {
    static let defaultValue: any LessonNotificationScheduler = MockLessonNotificationScheduler()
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
    
    var lessonScheduler: any LessonNotificationScheduler {
        get { self[LessonNotificationSchedulerKey.self] }
        set { self[LessonNotificationSchedulerKey.self] = newValue }
    }
}
