import SwiftUI

struct NoteEditorView: View {
    let noteID: UUID
    @ObservedObject var noteStore: NoteStore
    var onClose: () -> Void

    @State private var title: String = ""
    @State private var bodyText: String = ""
    @State private var color: NoteColor = .yellow
    @State private var savedLabel: String = "Saved · now"
    @FocusState private var isBodyFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            TextEditor(text: $bodyText)
                .font(.custom("Bradley Hand", size: 18))
                .scrollContentBackground(.hidden)
                .padding(12)
                .focused($isBodyFocused)
                .onChange(of: bodyText) { _, _ in scheduleSave() }
            Divider()
            footer
        }
        .background(color.swatch)
        .environment(\.colorScheme, .light)
        .onAppear(perform: load)
    }

    private var header: some View {
        HStack {
            TextField("Untitled note", text: $title)
                .textFieldStyle(.plain)
                .font(.system(size: 16, weight: .semibold))
                .onChange(of: title) { _, _ in scheduleSave() }
                .onSubmit { isBodyFocused = true }
            Spacer()
            Text(savedLabel)
                .font(.caption)
                .foregroundStyle(.secondary)
            Image(systemName: "pin")
                .foregroundStyle(.secondary)
        }
        .padding(12)
    }

    private var footer: some View {
        HStack {
            ForEach(NoteColor.allCases, id: \.self) { swatch in
                Circle()
                    .fill(swatch.swatch)
                    .frame(width: 18, height: 18)
                    .overlay(
                        Circle().stroke(.primary.opacity(swatch == color ? 0.6 : 0), lineWidth: 2)
                    )
                    .onTapGesture {
                        color = swatch
                        scheduleSave()
                    }
            }
            Spacer()
            Button(action: archive) {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 26, height: 26)
                    .background(.white.opacity(0.6), in: Circle())
                    .overlay(Circle().stroke(.black.opacity(0.15)))
            }
            .buttonStyle(.plain)
            .help("Mark complete")
            .accessibilityLabel("Mark complete")
            Button(role: .destructive, action: delete) {
                Image(systemName: "trash")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(Color.red.opacity(0.85), in: Circle())
            }
            .buttonStyle(.plain)
            .help("Delete")
            .accessibilityLabel("Delete")
        }
        .padding(12)
    }

    private func load() {
        guard let note = noteStore.note(id: noteID) else { return }
        title = note.title
        bodyText = note.body
        color = note.color
    }

    private func scheduleSave() {
        savedLabel = "Saving…"
        Task {
            try? await Task.sleep(for: .milliseconds(250))
            persist()
        }
    }

    private func persist() {
        guard var note = noteStore.note(id: noteID) else { return }
        note.title = title
        note.body = bodyText
        note.color = color
        noteStore.update(note)
        savedLabel = "Saved · now"
    }

    private func delete() {
        noteStore.delete(noteID)
        onClose()
    }

    private func archive() {
        noteStore.archive(noteID)
        onClose()
    }
}
