import Foundation

struct Note: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var body: String
    var color: NoteColor
    var createdAt: Date
    var updatedAt: Date
    var archivedAt: Date?
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        title: String = "",
        body: String = "",
        color: NoteColor = .yellow,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        archivedAt: Date? = nil,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.color = color
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.archivedAt = archivedAt
        self.sortOrder = sortOrder
    }

    var isArchived: Bool { archivedAt != nil }

    var tabLabel: String {
        title.isEmpty ? "UNTITLED" : title.uppercased()
    }
}
