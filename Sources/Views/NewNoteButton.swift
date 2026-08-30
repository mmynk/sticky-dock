import SwiftUI

struct NewNoteButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 11, weight: .semibold))
                .frame(width: 22, height: 22)
                .background(Circle().fill(.white))
                .foregroundStyle(.black.opacity(0.7))
        }
        .buttonStyle(.plain)
        .shadow(radius: 2)
    }
}
