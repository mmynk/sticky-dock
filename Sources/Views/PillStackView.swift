import SwiftUI

struct PillStackView: View {
    @ObservedObject var noteStore: NoteStore
    let onOpenNote: (UUID) -> Void

    @State private var isHovering = false

    private let maxVisible = 8

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            Spacer()
            ForEach(Array(visibleNotes.enumerated()), id: \.element.id) { index, note in
                NoteTabView(note: note, isExpanded: isHovering)
                    .onTapGesture { onOpenNote(note.id) }
                    .animation(.easeOut(duration: 0.18).delay(Double(index) * 0.045), value: isHovering)
            }
            if overflowCount > 0 {
                OverflowTabView(count: overflowCount)
            }
            if isHovering || noteStore.activeNotes.isEmpty {
                NewNoteButton { _ = noteStore.createNote() }
            }
            Spacer()
        }
        .padding(.trailing, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation { isHovering = hovering }
        }
    }

    private var visibleNotes: [Note] {
        Array(noteStore.activeNotes.prefix(maxVisible))
    }

    private var overflowCount: Int {
        max(0, noteStore.activeNotes.count - maxVisible)
    }
}
