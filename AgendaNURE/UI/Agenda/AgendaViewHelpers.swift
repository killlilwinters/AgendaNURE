//
//  AgendaView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

// MARK: - Data Models

struct PairViewModel: Hashable, Identifiable {
    var id: UUID = UUID()
    let lessons: [NURE.ScheduleEntry]
}

struct DayHeaderModel: Hashable, Identifiable {
    var id: Date { date }
    let date: Date
}

// MARK: - View Model

@MainActor
@Observable
final class ScheduleViewModel {
    
    var gridItems: [PairViewModel] = []
    var dayHeaders: [DayHeaderModel] = []
    var gridRows: [GridItem] = []
    
    var columnCount: Int { dayHeaders.count }
    
    func processSchedule(_ schedule: [NURE.ScheduleEntry]) {
        guard !schedule.isEmpty else { return }
        
        let calendar = Calendar.current
        
        let firstDate = calendar.startOfDay(
            for: schedule
                .min(by: { $0.startedAtDate < $1.endedAtDate })!.startedAtDate
        )
        let lastEventDate = calendar.startOfDay(
            for:
                schedule.max(
                    by: { $0.startedAtDate < $1.endedAtDate })!.startedAtDate
        )
        let lastDate = calendar.date(byAdding: .day, value: 5, to: lastEventDate)!
        
        var allDays: [Date] = []
        var currentDate = firstDate
        while currentDate <= lastDate {
            allDays.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        self.dayHeaders = allDays.map { DayHeaderModel(date: $0) }
        
        let allPairNumbers = schedule.map(\.numberPair)
        let minPair = allPairNumbers.min() ?? 1
        let maxPair = allPairNumbers.max() ?? 5
        let pairRange = minPair...maxPair
        
        self.gridRows = Array(repeating: GridItem(.flexible(), spacing: 4), count: pairRange.count)
        
        let groupedByDay = Dictionary(
            grouping: schedule,
            by: { calendar.startOfDay(for: $0.startedAtDate) }
        )
        
        var flattenedGridItems: [PairViewModel] = []
        for day in allDays {
            let lessonsForDay = groupedByDay[day] ?? []
            for pairNumber in pairRange {
                let lessonsForPair = lessonsForDay.filter { $0.numberPair == pairNumber }
                if lessonsForPair.isEmpty {
                    let dummyLesson = NURE.ScheduleEntry.dummy
                    flattenedGridItems.append(PairViewModel(lessons: [dummyLesson]))
                } else {
                    flattenedGridItems.append(PairViewModel(lessons: lessonsForPair))
                }
            }
        }
        self.gridItems = flattenedGridItems
    }
}

// MARK: - Main SwiftUI Views

struct ScheduleView: View {
    @Environment(\.nextEventTracker) var nextEventTracker
    
    @State private var viewModel = ScheduleViewModel()
    let schedule: [NURE.ScheduleEntry]
    
    private let columnWidth: CGFloat = 150
    private let itemSpacing: CGFloat = 8
    private let headerHeight: CGFloat = 44
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    // --- Header Row ---
                    HStack(spacing: itemSpacing) {
                        ForEach(viewModel.dayHeaders) { header in
                            DayHeaderView(date: header.date)
                                .frame(width: columnWidth, height: headerHeight)
                                .id(header.id.dayID)
                        }
                    }
                    .padding(.horizontal)
                    
                    // --- Grid ---
                    GridScrollView(
                        viewModel: viewModel,
                        columnWidth: columnWidth,
                        itemSpacing: itemSpacing
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom)
                }
                .onChange(of: viewModel.dayHeaders) {
                    let todayID = Date().dayID
                    withAnimation(.interactiveSpring(duration: 0.5)) {
                        proxy.scrollTo(todayID, anchor: .leading)
                    }
                }
            }
        }
        .onAppear {
            viewModel.processSchedule(schedule)
            nextEventTracker.schedule = schedule
        }
    }
}

// MARK: - GridScrollView
struct GridScrollView: View {
    var viewModel: ScheduleViewModel
    let columnWidth: CGFloat
    let itemSpacing: CGFloat
    
    var body: some View {
        ZStack {
            LazyHGrid(rows: viewModel.gridRows, spacing: itemSpacing) {
                ForEach(viewModel.gridItems) { pair in
                    PairCellView(pair: pair)
                        .frame(width: columnWidth)
                        .padding(.vertical, 3)
                }
            }
            .padding()
            
            GridBorders(
                columnCount: viewModel.columnCount,
                columnWidth: columnWidth,
                itemSpacing: itemSpacing
            )
        }
    }
}


// MARK: - Cell and Component Views

struct DayHeaderView: View {
    let date: Date
    
    var body: some View {
        Text(Formatters.horizontalDate.string(from: date))
            .font(.system(.body, design: .rounded).weight(.medium))
            .padding(.horizontal, 8)
            .frame(height: 30)
            .background(Calendar.current.isDateInToday(date) ? Color.red.opacity(0.5) : Color.clear)
            .clipShape(Capsule())
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }
}

struct PairCellView: View {
    @Environment(\.openURL) var openURL
    @Environment(\.lessonLinksManager) var linksManager
    
    let pair: PairViewModel
    
    @State private var selectedLesson: NURE.ScheduleEntry?
    @State private var initialSection: LessonDetailView.LessonSection?
    @State private var currentPresentationDetent: PresentationDetent = .medium
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(pair.lessons) { lesson in
                Button {
                    selectedLesson = lesson
                    initialSection = nil
                    currentPresentationDetent = .medium
                } label: {
                    LessonCellView(lesson: lesson)
                }
                .buttonStyle(.plain)
                .opacity(lesson.isDummy ? 0 : 1)
                .contextMenu {
                    let allLinks = linksManager.allLinks(for: lesson.subject.id)
                    if !allLinks.isEmpty {
                        let sortedTypes = Array(allLinks.keys).sorted(by: { $0.rawValue < $1.rawValue })
                        ForEach(sortedTypes, id: \.self) { type in
                            Section(type.name) {
                                ForEach(allLinks[type] ?? []) { link in
                                    Button {
                                        if let url = URL(string: link.url) {
                                            openURL(url)
                                        }
                                    } label: {
                                        Label(link.title, systemImage: "arrow.up.right.circle")
                                    }
                                }
                            }
                        }
                    } else {
                        Button {
                            selectedLesson = lesson
                            initialSection = .links
                            currentPresentationDetent = .large
                        } label: {
                            Label("No Links Available", systemImage: "link.badge.plus")
                        }
                    }
                }
            }
        }
        .sheet(item: $selectedLesson) { lesson in
            LessonDetailView(
                lesson: lesson,
                initialSection: initialSection
            )
            .presentationDetents([.medium, .large], selection: $currentPresentationDetent)
            .presentationDragIndicator(.visible)
        }
    }
}

struct LessonCellView: View {
    @Environment(\.nextEventTracker) var nextEventTracker
    @Environment(\.lessonLinksManager) var linksManager
    
    let lesson: NURE.ScheduleEntry
    
    var progress: Double {
        let nowTS = Date.now.timeIntervalSince1970
        let startTS = lesson.startedAtDate.timeIntervalSince1970
        let endTS = lesson.endedAtDate.timeIntervalSince1970
        let duration = endTS - startTS
        
        guard duration > 0 else { return 0 }
        return max(0, min((nowTS - startTS) / duration, 1))
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack(spacing: 4) {
                Rectangle()
                    .fill(lesson.type.color)
                    .frame(width: 4)
                    .padding(.horizontal, 2)
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .top) {
                        Text(lesson.subject.brief)
                            .font(.system(.headline, design: .rounded))
                            .lineLimit(2)
                        
                        Spacer()
                        
                        if !linksManager.links(for: lesson.subject.id, type: lesson.type).isEmpty {
                            Image(systemName: "link")
                                .font(.caption2)
                                .foregroundStyle(lesson.type.color)
                        }
                    }
                    
                    Text(lesson.auditorium.name).font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    Spacer(minLength: 0)
                    
                    Text("\(Formatters.timeFormatter.string(from: lesson.startedAtDate))-\(Formatters.timeFormatter.string(from: lesson.endedAtDate))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    ProgressView(value: progress)
                        .progressViewStyle(.linear)
                        .labelsHidden()
                        .id(nextEventTracker.currentDate)
                }
                .padding(.vertical, 4).padding(.trailing, 4)
            }
            .background(lesson.type.color.opacity(0.35))
            .clipShape(RoundedRectangle(cornerRadius: 4))
        }
    }
}

struct GridBorders: View {
    let columnCount: Int
    let columnWidth: CGFloat
    let itemSpacing: CGFloat
    
    var body: some View {
        LazyHStack(spacing: itemSpacing) {
            ForEach(0..<columnCount, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    .frame(width: columnWidth)
            }
        }
    }
}

#Preview {
    NavigationStack {
        AgendaView()
    }
}
