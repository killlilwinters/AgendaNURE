//
//  LessonDetailView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import SwiftUI

struct LessonDetailView: View {
    let lesson: NURE.ScheduleEntry
    
    var body: some View {
        ZStack {
            lesson.type.color.opacity(0.2).ignoresSafeArea()
            
            VStack {
                Text(lesson.subject.title)
                    .font(.title2)
                    .padding()
                Divider()
                VStack(alignment: .leading) {
                    Text("Type: \(lesson.type.rawValue)")
                    Text("Teachers: \(lesson.teachers.map(\.fullName).joined(separator: ", "))")
                    Text("Groups: \(lesson.groups.map(\.name).joined(separator: ", "))")
                    Text("Date: \(lesson.startedAtDate.formatted(.dateTime.weekday(.wide).day().month(.wide).year()))")
                    
                    Text("Time: \(lesson.startedAtDate.formatted(.dateTime.hour().minute()))-\(lesson.endedAtDate.formatted(.dateTime.hour().minute()))")
                }
                .frame(maxWidth: .infinity, alignment: .leading) // keeps children aligned left
                .padding()
            }
        }
    }
}

#Preview {
    LessonDetailView(lesson: .mock)
}
