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
    
    @State private var title: String
    @State private var url: String
    @State private var showError = false
    
    let onSave: (LessonLink) -> Void
    
    init(linkToEdit: LessonLink? = nil, onSave: @escaping (LessonLink) -> Void) {
        self.linkToEdit = linkToEdit
        self.onSave = onSave
        _title = State(initialValue: linkToEdit?.title ?? "")
        _url = State(initialValue: linkToEdit?.url ?? "")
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
                } footer: {
                    if showError {
                        Text("Please enter a valid URL")
                            .foregroundStyle(.red)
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
        onSave(link)
        dismiss()
    }
}

#Preview {
    AddLessonLinkView { _ in }
}
