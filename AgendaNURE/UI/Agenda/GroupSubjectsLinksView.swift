//
//  GroupSubjectsLinksView.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import SwiftUI

struct GroupSubjectsLinksView: View {
    @Environment(\.nureManager) var nureManager
    @Environment(\.lessonLinksManager) var linksManager
    @Environment(\.openURL) var openURL
    @Environment(\.dismiss) var dismiss
    
    let group: NURE.Group
    
    @State private var isLoading = false
    @State private var error: Error?
    @State private var selectedSubject: NURE.Subject?
    
    private var subjects: [NURE.Subject] {
        guard let schedule = nureManager.schedules[group.id] else { return [] }
        let allSubjects = schedule.entries.map { $0.subject }
        var uniqueSubjects: [NURE.Subject] = []
        var seenIds = Set<Int>()
        
        for subject in allSubjects {
            if !seenIds.contains(subject.id) {
                uniqueSubjects.append(subject)
                seenIds.insert(subject.id)
            }
        }
        
        return uniqueSubjects.sorted { $0.title < $1.title }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Loading subjects...")
                } else if let error = error {
                    ContentUnavailableView(
                        "Error loading schedule",
                        systemImage: "exclamationmark.triangle",
                        description: Text(error.localizedDescription)
                    )
                } else if subjects.isEmpty {
                    ContentUnavailableView(
                        "No subjects found",
                        systemImage: "book.closed",
                        description: Text("Check your internet connection or try another group.")
                    )
                } else {
                    List(subjects) { subject in
                        Button {
                            selectedSubject = subject
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(subject.title)
                                        .font(.headline)
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(subject.brief)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        
                                        let types = lessonTypes(for: subject.id)
                                        if !types.isEmpty {
                                            Menu {
                                                ForEach(types, id: \.self) { type in
                                                    Label {
                                                        Text(type.name)
                                                    } icon: {
                                                        Image(systemName: "circle.fill")
                                                    }
                                                }
                                            } label: {
                                                HStack(spacing: 4) {
                                                    ForEach(types, id: \.self) { type in
                                                        Circle()
                                                            .fill(type.color)
                                                            .frame(width: 12, height: 12)
                                                    }
                                                }
                                                .padding(4)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .fill(.clear)
                                                        .conditionalGlass(
                                                            shape: .capsule,
                                                            fallbackBackground: Color(.secondarySystemGroupedBackground)
                                                        )
                                                )
                                                .contentShape(.capsule)
                                            }
                                        }
                                    }
                                }
                                
                                Spacer()
                                
                                let linksCount = linksManager.allLinks(for: subject.id).values.flatMap { $0 }.count
                                if linksCount > 0 {
                                    HStack(spacing: 4) {
                                        Image(systemName: "link")
                                        Text("\(linksCount)")
                                    }
                                    .font(.caption.bold())
                                    .foregroundStyle(.blue)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1), in: Capsule())
                                }
                                
                                Image(systemName: "chevron.right")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle(group.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .sheet(item: $selectedSubject) { subject in
                SubjectLinksDetailView(subject: subject)
            }
            .task {
                await loadScheduleIfNeeded()
            }
        }
    }
    
    private func lessonTypes(for subjectId: Int) -> [NURE.ScheduleEntry.EntryType] {
        guard let schedule = nureManager.schedules[group.id] else { return [] }
        let entries = schedule.entries.filter { $0.subject.id == subjectId }
        let types = Set(entries.map { $0.type })
        return Array(types).sorted { $0.rawValue < $1.rawValue }
    }
    
    private func loadScheduleIfNeeded() async {
        if nureManager.schedules[group.id] != nil { return }
        
        isLoading = true
        do {
            try await nureManager.getEntries(for: group.id)
        } catch {
            self.error = error
        }
        isLoading = false
    }
}

struct SubjectLinksDetailView: View {
    @Environment(\.lessonLinksManager) var linksManager
    @Environment(\.openURL) var openURL
    @Environment(\.dismiss) var dismiss
    
    let subject: NURE.Subject
    @State private var linkToEdit: LessonLink?
    @State private var linkToEditType: String?
    @State private var showingAddLink = false
    
    var body: some View {
        NavigationStack {
            List {
                let allLinks = linksManager.allLinks(for: subject.id)
                let types = allLinks.keys.sorted()
                
                if allLinks.isEmpty {
                    Section {
                        ContentUnavailableView(
                            "No links",
                            systemImage: "link.badge.plus",
                            description: Text("Add your first link for this subject.")
                        )
                    }
                } else {
                    ForEach(types, id: \.self) { type in
                        Section(header: Text(type == LiveLessonLinksManager.sharedType ? "Shared Links" : type)) {
                            ForEach(allLinks[type] ?? []) { link in
                                linkRow(link, type: type)
                            }
                        }
                    }
                }
            }
            .navigationTitle(subject.brief)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showingAddLink = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingAddLink, onDismiss: { linkToEdit = nil; linkToEditType = nil }) {
                AddLessonLinkView(linkToEdit: linkToEdit, initialType: linkToEditType ?? LiveLessonLinksManager.sharedType) { newLink, selectedType in
                    if let oldType = linkToEditType {
                        if oldType != selectedType {
                            try? linksManager.removeLink(newLink, for: subject.id, type: oldType)
                            try? linksManager.addLink(newLink, for: subject.id, type: selectedType)
                        } else {
                            try? linksManager.updateLink(newLink, for: subject.id, type: selectedType)
                        }
                    } else {
                        try? linksManager.addLink(newLink, for: subject.id, type: selectedType)
                    }
                }
            }
        }
    }
    
    private func linkRow(_ link: LessonLink, type: String) -> some View {
        HStack {
            Button {
                if let url = URL(string: link.url) {
                    openURL(url)
                }
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(link.title)
                        .font(.subheadline.weight(.medium))
                    Text(link.url)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Menu {
                Button {
                    linkToEdit = link
                    linkToEditType = type
                    showingAddLink = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                
                Button(role: .destructive) {
                    try? linksManager.removeLink(link, for: subject.id, type: type)
                } label: {
                    Label("Remove", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
