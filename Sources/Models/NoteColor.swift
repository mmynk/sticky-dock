import SwiftUI

enum NoteColor: String, Codable, CaseIterable {
    case yellow
    case coral
    case mint
    case sky
    case lavender

    var swatch: Color {
        switch self {
        case .yellow: Color(red: 0.98, green: 0.82, blue: 0.36)
        case .coral: Color(red: 0.98, green: 0.5, blue: 0.42)
        case .mint: Color(red: 0.64, green: 0.89, blue: 0.75)
        case .sky: Color(red: 0.6, green: 0.8, blue: 0.98)
        case .lavender: Color(red: 0.78, green: 0.73, blue: 0.96)
        }
    }
}
