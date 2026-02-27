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
    let initialType: NURE.ScheduleEntry.EntryType
    
    @State private var title: String
    @State private var url: String
    @State private var selectedType: NURE.ScheduleEntry.EntryType
    @State private var showError = false
    
    let onSave: (LessonLink) -> Void
    
    var isSaveButtonDisabled: Bool {
        title.isEmpty || url.isEmpty
    }
    
    var navigationTitle: LocalizedStringKey {
        linkToEdit == nil ? "Add Link" : "Edit Link"
    }
    
    init(linkToEdit: LessonLink? = nil, initialType: NURE.ScheduleEntry.EntryType = .shared, onSave: @escaping (LessonLink) -> Void) {
        self.linkToEdit = linkToEdit
        self.initialType = initialType
        self.onSave = onSave
        self._title = State(initialValue: linkToEdit?.title ?? "")
        self._url = State(initialValue: linkToEdit?.url ?? "")
        self._selectedType = State(initialValue: linkToEdit?.type ?? initialType)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title (e.g., Google Meet)", text: $title)
                    TextField("URL (e.g., https://...)", text: $url)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("Link Details")
                } footer: {
                    if showError {
                        Text("Please enter a valid URL")
                            .foregroundStyle(.red)
                    }
                }
                
                Section {
                    Picker("Apply to", selection: $selectedType) {
                        ForEach(NURE.ScheduleEntry.EntryType.allCases, id: \.self) { type in
                            Text(type.name).tag(type)
                        }
                    }
                } header: {
                    Text("Visibility")
                } footer: {
                    if selectedType == .shared {
                        Text("This link will be visible for all types of this subject.")
                    } else {
                        Text("This link will only be visible for \(Text(selectedType.name)) lessons of this subject.")
                    }
                }
            }
            .navigationTitle(navigationTitle)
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
                    .disabled(isSaveButtonDisabled)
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
        
        if let editing = linkToEdit {
            editing.title = title
            editing.url = formattedURL
            editing.type = selectedType
            onSave(editing)
        } else {
            let link = LessonLink(subjectId: 0, type: selectedType, title: title, url: formattedURL)
            onSave(link)
        }
        dismiss()
    }
}

#Preview {
    AddLessonLinkView { _ in }
}
