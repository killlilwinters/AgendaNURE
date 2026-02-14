//
//  LessonDetailView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import SwiftUI

struct LessonDetailView: View {
    enum LessonSection: Hashable {
        case links
    }
    
    @Environment(\.lessonLinksManager) var linksManager
    @Environment(\.openURL) var openURL
    
    let lesson: NURE.ScheduleEntry
    var initialSection: LessonSection? = nil
    
    @State private var showingAddLink = false
    @State private var linkToEdit: LessonLink?
    @State private var linkToEditType: String?
    @State private var selectedGroup: String?
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical) {
                VStack(spacing: 0) {
                    // MARK: - Header
                    headerSection
                    
                    // MARK: - Info Cards
                    VStack(spacing: 12) {
                        infoRow(
                            icon: "bookmark.fill",
                            label: "Type",
                            value: lesson.type.rawValue,
                            tintColor: lesson.type.color
                        )
                        
                        infoRow(
                            icon: "mappin.and.ellipse",
                            label: "Auditorium",
                            value: lesson.auditorium.name,
                            tintColor: .blue
                        )
                        
                        teachersSection
                        
                        groupsSection
                        
                        dateTimeSection
                        
                        linksSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                }
                .padding(.top)
            }
            .task {
                guard let initialSection else { return }
                
                try? await Task.sleep(for: .seconds(0.5))
                withAnimation(.bouncy(duration: 0.2)) {
                    proxy.scrollTo(initialSection)
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Color(.systemGroupedBackground).opacity(0.2))
        .sheet(isPresented: $showingAddLink, onDismiss: { linkToEdit = nil; linkToEditType = nil }) {
            let initialType = linkToEditType ?? (lesson.isDummy ? LiveLessonLinksManager.sharedType : lesson.type.rawValue)
            AddLessonLinkView(linkToEdit: linkToEdit, initialType: initialType) { newLink, selectedType in
                if let oldType = linkToEditType {
                    if oldType != selectedType {
                        try? linksManager.removeLink(newLink, for: lesson.subject.id, type: oldType)
                        try? linksManager.addLink(newLink, for: lesson.subject.id, type: selectedType)
                    } else {
                        try? linksManager.updateLink(newLink, for: lesson.subject.id, type: selectedType)
                    }
                } else {
                    try? linksManager.addLink(newLink, for: lesson.subject.id, type: selectedType)
                }
            }
        }
        .sheet(
            isPresented: .init(get: { selectedGroup != nil }, set: { !$0 ? { selectedGroup = nil }() : () })
        ) {
            if let groupName = selectedGroup {
                NavigationStack {
                    GroupListView(searchText: groupName)
                }
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            // Entry type icon
            ZStack {
                Circle()
                    .fill(lesson.type.color.opacity(0.15))
                    .frame(width: 56, height: 56)
                
                Image(systemName: lesson.type.systemImage)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(lesson.type.color)
            }
            .padding(.top, 24)
            
            // Title
            Text(lesson.subject.title)
                .font(.title3.weight(.bold))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            // Brief code badge
            Text(lesson.subject.brief)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .conditionalGlass(
                    shape: Capsule(),
                    fallbackBackground: lesson.type.color.opacity(0.12),
                    tintColor: lesson.type.color
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 8)
        .contextMenu {
            let allLinks = linksManager.allLinks(for: lesson.subject.id)
            let hasLinks = !allLinks.isEmpty
            
            if hasLinks {
                ForEach(Array(allLinks.keys).sorted(), id: \.self) { type in
                    Section(type == LiveLessonLinksManager.sharedType ? "Shared" : type) {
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
                    showingAddLink = true
                } label: {
                    Label("Add Link", systemImage: "link.badge.plus")
                }
            }
        }
    }
    
    // MARK: - Info Row
    
    private func infoRow(
        icon: String,
        label: LocalizedStringKey,
        value: String,
        tintColor: Color
    ) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(tintColor.opacity(0.12))
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(tintColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline.weight(.medium))
            }
            
            Spacer()
        }
        .padding(12)
        .conditionalGlass(
            shape: RoundedRectangle(cornerRadius: 14, style: .continuous),
            fallbackBackground: Color(.secondarySystemGroupedBackground)
        )
    }
    
    // MARK: - Teachers Section
    
    private var teachersSection: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.indigo.opacity(0.12))
                    .frame(width: 36, height: 36)
                
                Image(systemName: "person.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.indigo)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Teachers")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(lesson.teachers) { teacher in
                        Text(teacher.fullName)
                            .font(.subheadline.weight(.medium))
                    }
                }
            }
            
            Spacer()
        }
        .padding(12)
        .conditionalGlass(
            shape: RoundedRectangle(cornerRadius: 14, style: .continuous),
            fallbackBackground: Color(.secondarySystemGroupedBackground)
        )
    }
    
    // MARK: - Groups Section (Brick Layout)
    private var groupsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.teal.opacity(0.12))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.teal)
                }
                
                Text("Groups")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Text("\(lesson.groups.count)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.teal)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.teal.opacity(0.1), in: Capsule())
            }
            
            BrickLayout(verticalSpacing: 8, horizontalSpacing: 8) {
                ForEach(lesson.groups) { group in
                    Button {
                        selectedGroup = group.name
                    } label: {
                        groupChip(group)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(12)
        .conditionalGlass(
            shape: RoundedRectangle(cornerRadius: 14, style: .continuous),
            fallbackBackground: Color(.secondarySystemGroupedBackground)
        )
    }
    
    private func groupChip(_ group: NURE.Group) -> some View {
        Text(group.name)
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .conditionalGlass(
                shape: Capsule(),
                fallbackBackground: Color.blue.opacity(0.1),
                tintColor: .blue
            )
    }
    
    // MARK: - Date & Time Section
    private var dateTimeSection: some View {
        HStack(spacing: 12) {
            // Date block
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.orange.opacity(0.12))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: "calendar")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.orange)
                }
                
                Text("Date")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text(lesson.startedAtDate.formatted(.dateTime.day().month(.abbreviated)))
                    .font(.subheadline.weight(.bold))
                
                Text(lesson.startedAtDate.formatted(.dateTime.weekday(.wide)))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .conditionalGlass(
                shape: RoundedRectangle(cornerRadius: 14, style: .continuous),
                fallbackBackground: Color(.secondarySystemGroupedBackground)
            )
            
            // Time block
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.mint.opacity(0.12))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: "clock.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.mint)
                }
                
                Text("Time")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text(lesson.startedAtDate.formatted(.dateTime.hour().minute()))
                    .font(.subheadline.weight(.bold))
                
                Text(lesson.endedAtDate.formatted(.dateTime.hour().minute()))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .conditionalGlass(
                shape: RoundedRectangle(cornerRadius: 14, style: .continuous),
                fallbackBackground: Color(.secondarySystemGroupedBackground)
            )
        }
    }
    
    // MARK: - Links Section
    private var linksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.blue.opacity(0.12))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: "link")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.blue)
                }
                
                Text("Links")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Button {
                    linkToEditType = lesson.type.rawValue
                    showingAddLink = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.blue)
                }
            }
            
            let allSubjectLinks = linksManager.allLinks(for: lesson.subject.id)
            let specificTypeLinks = allSubjectLinks[lesson.type.rawValue] ?? []
            let sharedLinks = allSubjectLinks[LiveLessonLinksManager.sharedType] ?? []
            
            if specificTypeLinks.isEmpty && sharedLinks.isEmpty {
                Text("No links attached yet. Add links like Google Meet or Zoom to open them quickly.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .italic()
                    .padding(.vertical, 4)
            } else {
                VStack(spacing: 8) {
                    ForEach(sharedLinks) { link in
                        linkRow(link, type: LiveLessonLinksManager.sharedType, isShared: true)
                    }
                    
                    ForEach(specificTypeLinks) { link in
                        linkRow(link, type: lesson.type.rawValue, isShared: false)
                    }
                }
            }
        }
        .padding(12)
        .conditionalGlass(
            shape: RoundedRectangle(cornerRadius: 14, style: .continuous),
            fallbackBackground: Color(.secondarySystemGroupedBackground)
        )
        .id(LessonSection.links)
    }

    private func linkRow(_ link: LessonLink, type: String, isShared: Bool) -> some View {
        HStack {
            Button {
                if let url = URL(string: link.url) {
                    openURL(url)
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.up.right.circle.fill")
                        .foregroundStyle(isShared ? .orange : .blue)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(link.title)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.primary)
                            
                            if isShared {
                                Text("Shared")
                                    .font(.system(size: 8, weight: .bold))
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(Color.orange.opacity(0.2), in: Capsule())
                                    .foregroundStyle(.orange)
                            }
                        }
                        
                        Text(link.url)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                }
            }
            
            Menu {
                Button {
                    linkToEdit = link
                    linkToEditType = type
                    showingAddLink = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                
                Button(role: .destructive) {
                    try? linksManager.removeLink(link, for: lesson.subject.id, type: type)
                } label: {
                    Label("Remove", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundStyle(.secondary)
                    .padding(4)
            }
        }
        .padding(10)
        .background((isShared ? Color.orange : Color.blue).opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Entry Type System Image

extension NURE.ScheduleEntry.EntryType {
    var systemImage: String {
        switch self {
        case .lecture: "book.fill"
        case .practical: "pencil.and.ruler.fill"
        case .laboratory: "flask.fill"
        case .consultation: "bubble.left.and.text.bubble.right.fill"
        case .pass: "checkmark.seal.fill"
        case .exam: "doc.text.fill"
        case .termPaper: "doc.richtext.fill"
        }
    }
}

#Preview {
    LessonDetailView(lesson: .mock)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
}
