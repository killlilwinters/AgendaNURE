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
    
    let onSave: (LessonLink) -> Void
    
    private let availableTypes: [String] = {
        var types = [LiveLessonLinksManager.sharedType]
        
        NURE.ScheduleEntry.EntryType.allCases.forEach {
            types.append($0.rawValue)
        }
        
        return types
    }()
    
    var isSaveButtonDisabled: Bool {
        title.isEmpty || url.isEmpty
    }
    
    var navigationTitle: String {
        linkToEdit == nil ? "Add Link" : "Edit Link"
    }
    
    init(linkToEdit: LessonLink? = nil, initialType: String = LiveLessonLinksManager.sharedType, onSave: @escaping (LessonLink) -> Void) {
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
                        ForEach(availableTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                } header: {
                    Text("Visibility")
                } footer: {
                    Text(
                        selectedType == LiveLessonLinksManager.sharedType
                        ? "This link will be visible for all types of this subject."
                        : "This link will only be visible for \(selectedType) lessons of this subject."
                    )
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
