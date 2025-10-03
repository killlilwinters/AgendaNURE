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
            
            ScrollView(.vertical) {
                VStack {
                    Text(lesson.subject.title)
                        .font(.title2)
                        .padding()
                    Divider()
                        .padding(.bottom)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Type: ")
                            .bold() +
                        Text(lesson.type.rawValue)
                        
                        Text("Teachers: ")
                            .bold() +
                        Text(lesson.teachers.map(\.fullName).joined(separator: ", "))
                        
                        Text("Groups: ")
                            .bold() +
                        Text(lesson.groups.map(\.name).joined(separator: ", "))
                        
                        Text("Date: ")
                            .bold() +
                        Text(lesson.startedAtDate.formatted(.dateTime.weekday(.wide).day().month(.wide).year()))
                        
                        Text("Time: ")
                            .bold() +
                        Text("\(lesson.startedAtDate.formatted(.dateTime.hour().minute()))-\(lesson.endedAtDate.formatted(.dateTime.hour().minute()))")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading) // keeps children aligned left
                }
                .padding()
                .padding(.top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

#Preview {
    LessonDetailView(lesson: .mock)
}
