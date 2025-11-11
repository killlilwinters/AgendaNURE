//
//  LiveNextEventTracker.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 03.10.2025.
//

import SwiftUI
import Combine

@Observable
final class LiveNextEventTracker: NextEventTracker {
    private(set) var currentDate: Date = .now
    private(set) var nextEvent: NextEvent?
    
    @ObservationIgnored var schedule: [NURE.ScheduleEntry] {
        didSet {
            recomputeNextEvent(from: .now)
        }
    }
    
    private var timerCancellable: AnyCancellable?
    
    init(schedule: [NURE.ScheduleEntry] = []) {
        self.schedule = schedule
        recomputeNextEvent(from: .now)
        startTimer()
    }
    
    func recomputeNextEvent(from currentDate: Date) {
        nextEvent = schedule.nextEvent(from: currentDate)
    }
    
    private func startTimer() {
        // Update every second to catch in-progress/next transitions
        timerCancellable = Timer.publish(every: 5, tolerance: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] now in
                self?.currentDate = now
                self?.recomputeNextEvent(from: now)
            }
    }
    
    deinit {
        timerCancellable?.cancel()
    }
}
