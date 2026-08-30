import SwiftUI

enum NoteColor: String, Codable, CaseIterable {
    case yellow
    case coral
    case mint
    case sky
    case lavender

    var swatch: Color {
        switch self {
        case .yellow: Color(red: 0.99, green: 0.86, blue: 0.48)
        case .coral: Color(red: 0.98, green: 0.64, blue: 0.58)
        case .mint: Color(red: 0.72, green: 0.91, blue: 0.8)
        case .sky: Color(red: 0.68, green: 0.85, blue: 0.98)
        case .lavender: Color(red: 0.83, green: 0.79, blue: 0.965)
        }
    }
}
