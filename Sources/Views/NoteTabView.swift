import SwiftUI

struct NoteTabView: View {
    let note: Note
    let isExpanded: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(note.color.swatch)
            .frame(width: isExpanded ? 26 : 6, height: isExpanded ? 64 : 18)
            .overlay(alignment: .center) {
                if isExpanded {
                    Text(note.tabLabel)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.65))
                        .rotationEffect(.degrees(-90))
                        .fixedSize()
                }
            }
            .shadow(color: .black.opacity(isExpanded ? 0.15 : 0), radius: 3, y: 1)
            .contentShape(Rectangle())
    }
}
