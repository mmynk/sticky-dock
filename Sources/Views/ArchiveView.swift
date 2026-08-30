import SwiftUI

struct ArchiveView: View {
    @ObservedObject var noteStore: NoteStore

    var body: some View {
        Group {
            if noteStore.archivedNotes.isEmpty {
                emptyState
            } else {
                List(noteStore.archivedNotes) { note in
                    row(for: note)
                }
            }
        }
        .frame(minWidth: 360, minHeight: 420)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "archivebox")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("No archived notes")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func row(for note: Note) -> some View {
        HStack {
            Circle()
                .fill(note.color.swatch)
                .frame(width: 12, height: 12)
            VStack(alignment: .leading, spacing: 2) {
                Text(note.tabLabel)
                    .font(.system(size: 13, weight: .semibold))
                if let archivedAt = note.archivedAt {
                    Text("Archived \(archivedAt.formatted(.relative(presentation: .named)))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Updated \(note.updatedAt.formatted(.relative(presentation: .named)))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button("Restore") {
                noteStore.unarchive(note.id)
            }
            Button("Delete Permanently", role: .destructive) {
                noteStore.delete(note.id)
            }
        }
        .padding(.vertical, 4)
    }
}
