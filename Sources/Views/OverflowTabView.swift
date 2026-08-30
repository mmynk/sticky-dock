import SwiftUI

struct OverflowTabView: View {
    let count: Int

    var body: some View {
        Text("+\(count) more")
            .font(.system(size: 9, weight: .medium))
            .foregroundStyle(.secondary)
            .padding(.vertical, 4)
    }
}
