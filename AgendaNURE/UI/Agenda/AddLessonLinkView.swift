//
//  AddLessonLinkView.swift
//  AgendaNURE
//
//  Created by Antigravity on 13.02.2026.
//

import SwiftUI

struct AddLessonLinkView: View {
    @Environment(\.dismiss) var dismiss
    
    let linkToEdit: LessonLink?
    let initialType: String
    
    @State private var title: String
    @State private var url: String
    @State private var selectedType: String
    @State private var showError = false
    
    let onSave: (LessonLink, String) -> Void
    
    private let availableTypes: [String] = {
        var types = [LiveLessonLinksManager.sharedType]
        types.append(contentsOf: [
            NURE.ScheduleEntry.EntryType.lecture.rawValue,
            NURE.ScheduleEntry.EntryType.practical.rawValue,
            NURE.ScheduleEntry.EntryType.laboratory.rawValue,
            NURE.ScheduleEntry.EntryType.consultation.rawValue,
            NURE.ScheduleEntry.EntryType.pass.rawValue,
            NURE.ScheduleEntry.EntryType.exam.rawValue,
            NURE.ScheduleEntry.EntryType.termPaper.rawValue
        ])
        return types
    }()
    
    init(linkToEdit: LessonLink? = nil, initialType: String = LiveLessonLinksManager.sharedType, onSave: @escaping (LessonLink, String) -> Void) {
        self.linkToEdit = linkToEdit
        self.initialType = initialType
        self.onSave = onSave
        _title = State(initialValue: linkToEdit?.title ?? "")
        _url = State(initialValue: linkToEdit?.url ?? "")
        _selectedType = State(initialValue: initialType)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Link Details") {
                    TextField("Title (e.g., Google Meet)", text: $title)
                    TextField("URL (e.g., https://...)", text: $url)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
                
                Section {
                    Picker("Apply to", selection: $selectedType) {
                        ForEach(availableTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                } header: {
                    Text("Visibility")
                } footer: {
                    if showError {
                        Text("Please enter a valid URL")
                            .foregroundStyle(.red)
                    } else {
                        Text(selectedType == LiveLessonLinksManager.sharedType ?
                             "This link will be visible for all types of this subject." :
                                "This link will only be visible for \(selectedType) lessons of this subject.")
                    }
                }
            }
            .navigationTitle(linkToEdit == nil ? "Add Link" : "Edit Link")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(title.isEmpty || url.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        var formattedURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
        if !formattedURL.lowercased().hasPrefix("http://") && !formattedURL.lowercased().hasPrefix("https://") {
            formattedURL = "https://" + formattedURL
        }
        
        guard let _ = URL(string: formattedURL) else {
            showError = true
            return
        }
        
        let link = LessonLink(id: linkToEdit?.id ?? UUID(), title: title, url: formattedURL)
        onSave(link, selectedType)
        dismiss()
    }
}

#Preview {
    AddLessonLinkView { _, _ in }
}
