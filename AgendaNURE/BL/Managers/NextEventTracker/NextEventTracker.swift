//
//  NextEventTracker.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 03.10.2025.
//


import SwiftUI
import Combine

protocol NextEventTracker: AnyObject & Observable {
    var currentDate: Date { get }
    var nextEvent: NextEvent? { get }
    var schedule: [NURE.ScheduleEntry] { get set }
    
    func recomputeNextEvent(from currentDate: Date)
}
