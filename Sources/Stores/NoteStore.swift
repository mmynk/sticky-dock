import Foundation
import Combine

@MainActor
final class NoteStore: ObservableObject {
    static let shared = NoteStore()

    @Published private(set) var notes: [Note] = []

    private let fileURL: URL
    private var saveTask: Task<Void, Never>?

    private init() {
        let supportDir = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("StickyDock", isDirectory: true)
        try? FileManager.default.createDirectory(at: supportDir, withIntermediateDirectories: true)
        fileURL = supportDir.appendingPathComponent("notes.json")
        load()
    }

    var activeNotes: [Note] {
        notes.filter { !$0.isArchived }.sorted { $0.sortOrder < $1.sortOrder }
    }

    var archivedNotes: [Note] {
        notes.filter(\.isArchived).sorted { $0.updatedAt > $1.updatedAt }
    }

    func note(id: UUID) -> Note? {
        notes.first { $0.id == id }
    }

    @discardableResult
    func createNote(color: NoteColor? = nil) -> Note {
        let resolvedColor = color ?? NoteColor.allCases[notes.count % NoteColor.allCases.count]
        let note = Note(color: resolvedColor, sortOrder: (notes.map(\.sortOrder).max() ?? 0) + 1)
        notes.append(note)
        scheduleSave()
        return note
    }

    func update(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        var updated = note
        updated.updatedAt = .now
        notes[index] = updated
        scheduleSave()
    }

    func archive(_ id: UUID) {
        guard let index = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[index].archivedAt = .now
        scheduleSave()
    }

    func unarchive(_ id: UUID) {
        guard let index = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[index].archivedAt = nil
        scheduleSave()
    }

    func delete(_ id: UUID) {
        notes.removeAll { $0.id == id }
        scheduleSave()
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            self?.persist()
        }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(notes) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode([Note].self, from: data) {
            notes = decoded
            return
        }
        let backupURL = fileURL.deletingLastPathComponent()
            .appendingPathComponent("notes.corrupt-\(Int(Date().timeIntervalSince1970)).json")
        try? FileManager.default.moveItem(at: fileURL, to: backupURL)
        print("StickyDock: notes.json failed to decode; backed up to \(backupURL.lastPathComponent)")
    }
}
