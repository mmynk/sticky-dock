import SwiftUI
import HighlightedTextEditor

struct NoteEditorView: View {
    let noteID: UUID
    @ObservedObject var noteStore: NoteStore
    var onClose: () -> Void

    @State private var title: String = ""
    @State private var bodyText: String = ""
    @State private var color: NoteColor = .yellow
    @State private var savedLabel: String = "Saved · now"
    @State private var isBodyFocused: Bool = false
    @State private var bodyTextViewHolder = BodyTextViewHolder()

    private var bodyFont: NSFont { NSFont(name: "Bradley Hand", size: 18) ?? NSFont.systemFont(ofSize: 18) }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            HighlightedTextEditor(text: $bodyText, highlightRules: MarkdownStyler.rules(baseFont: bodyFont))
                .introspect { editor in
                    editor.textView.drawsBackground = false
                    editor.scrollView?.drawsBackground = false
                    editor.textView.appearance = NSAppearance(named: .aqua)
                    editor.textView.textContainerInset = .zero
                    editor.textView.isAutomaticQuoteSubstitutionEnabled = false
                    editor.textView.isAutomaticDashSubstitutionEnabled = false
                    editor.textView.isAutomaticTextReplacementEnabled = false
                    bodyTextViewHolder.textView = editor.textView
                }
                .onEditingChanged { isBodyFocused = true }
                .onCommit { isBodyFocused = false }
                .padding(12)
                .onChange(of: bodyText) { oldValue, newValue in
                    let action = MarkdownListContinuation.handleReturn(old: oldValue, new: newValue)
                    let bodyTextView = bodyTextViewHolder.textView
                    if let action, let bodyTextView {
                        // Apply as a real edit through the text view, the same way a
                        // keystroke would: AppKit advances the cursor to the right
                        // place on its own, so there's no selection to restore after.
                        // Deferred because this onChange is itself still running inside
                        // the call stack of the original insertText (from the native
                        // Enter keypress) — calling insertText again reentrantly, before
                        // that first edit finishes, is silently dropped by AppKit.
                        DispatchQueue.main.async {
                            switch action {
                            case .insert(let text):
                                bodyTextView.insertText(text, replacementRange: bodyTextView.selectedRange())
                            case .exitList(let range):
                                bodyTextView.insertText("", replacementRange: range)
                            }
                        }
                        scheduleSave()
                        return
                    }

                    let converted = MarkdownStyler.convertBulletMarkers(in: newValue)
                    if converted != bodyText {
                        bodyText = converted
                    }
                    scheduleSave()
                }
                .onChange(of: isBodyFocused) { _, focused in
                    guard focused, let bodyTextView = bodyTextViewHolder.textView else { return }
                    bodyTextView.window?.makeFirstResponder(bodyTextView)
                }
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
