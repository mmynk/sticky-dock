import AppKit
import HighlightedTextEditor

/// Markdown syntax rules for the note body editor, expressed as data for
/// `HighlightedTextEditor` rather than hand-rolled NSTextView code. We can't use the
/// library's bundled `.markdown` preset because it hardcodes the system font as the
/// base font (so headings would render in a different typeface than the rest of the
/// note's "Bradley Hand" style), and it dims list markers without using colors safe
/// for a note face that's always forced light regardless of system Dark Mode.
enum MarkdownStyler {
    private static let boldRegex = try! NSRegularExpression(pattern: "\\*\\*([^*\\n]+)\\*\\*")
    private static let italicRegex = try! NSRegularExpression(pattern: "(?<!\\*)\\*([^*\\n]+)\\*(?!\\*)")
    private static let codeRegex = try! NSRegularExpression(pattern: "`([^`\\n]+)`")
    private static let headingRegex = try! NSRegularExpression(pattern: "^(#{1,3})[ \\t]+.*$", options: [.anchorsMatchLines])
    private static let listMarkerRegex = try! NSRegularExpression(pattern: "^[ \\t]*([-*•]|\\d+\\.)[ \\t]+", options: [.anchorsMatchLines])
    private static let quoteRegex = try! NSRegularExpression(pattern: "^>[ \\t]?.*$", options: [.anchorsMatchLines])
    private static let bulletMarkerRegex = try! NSRegularExpression(pattern: "^([ \\t]*)[-*]([ \\t]+)", options: [.anchorsMatchLines])
    private static let strikethroughRegex = try! NSRegularExpression(pattern: "~~([^~\\n]+)~~")
    static let checklistBoxRegex = try! NSRegularExpression(pattern: "^[ \\t]*-[ \\t](\\[[ xX]\\])[ \\t]+", options: [.anchorsMatchLines])
    private static let checklistPrefixRegex = try! NSRegularExpression(pattern: "^[ \\t]*-[ \\t]\\[[ xX]\\][ \\t]*", options: [.anchorsMatchLines])
    private static let checkedLineRegex = try! NSRegularExpression(pattern: "^[ \\t]*-[ \\t]\\[[xX]\\][ \\t].*$", options: [.anchorsMatchLines])

    /// The note face is always rendered in forced-light appearance regardless of
    /// system dark mode, so these are fixed black-based literals rather than dynamic
    /// system colors: calling `withAlphaComponent` on a dynamic color like
    /// `NSColor.labelColor` snapshots it using whatever appearance is ambient at call
    /// time (not the text view's), which can bake in white when the system is in
    /// Dark Mode — invisible text on a light note.
    private static let dimColor = NSColor.black.withAlphaComponent(0.35)
    private static let quoteColor = NSColor.black.withAlphaComponent(0.55)
    private static let codeBackground = NSColor.black.withAlphaComponent(0.08)
    private static let struckColor = NSColor.black.withAlphaComponent(0.45)

    static func rules(baseFont: NSFont) -> [HighlightRule] {
        [
            HighlightRule(pattern: .all, formattingRule: TextFormattingRule(key: .font, value: baseFont)),
            HighlightRule(pattern: .all, formattingRule: TextFormattingRule(key: .foregroundColor, value: NSColor.black)),
            HighlightRule(pattern: quoteRegex, formattingRules: [
                TextFormattingRule(fontTraits: .italic),
                TextFormattingRule(key: .foregroundColor, value: quoteColor),
            ]),
            HighlightRule(pattern: headingRegex, formattingRules: [
                TextFormattingRule(fontTraits: .bold),
                TextFormattingRule(key: .font, calculateValue: { content, _ in
                    let level = content.prefix(while: { $0 == "#" }).count
                    let scale: CGFloat = level == 1 ? 1.35 : (level == 2 ? 1.2 : 1.08)
                    return NSFontManager.shared.convert(
                        NSFont(descriptor: baseFont.fontDescriptor, size: baseFont.pointSize * scale) ?? baseFont,
                        toHaveTrait: .boldFontMask
                    )
                }),
            ]),
            HighlightRule(pattern: boldRegex, formattingRule: TextFormattingRule(fontTraits: .bold)),
            HighlightRule(pattern: italicRegex, formattingRule: TextFormattingRule(fontTraits: .italic)),
            HighlightRule(pattern: codeRegex, formattingRules: [
                TextFormattingRule(key: .font, value: NSFont.monospacedSystemFont(ofSize: baseFont.pointSize * 0.9, weight: .regular)),
                TextFormattingRule(key: .backgroundColor, value: codeBackground),
            ]),
            HighlightRule(pattern: listMarkerRegex, formattingRule: TextFormattingRule(key: .foregroundColor, value: dimColor)),
            HighlightRule(pattern: strikethroughRegex, formattingRules: [
                TextFormattingRule(key: .strikethroughStyle, value: NSUnderlineStyle.single.rawValue),
                TextFormattingRule(key: .foregroundColor, value: struckColor),
            ]),
            HighlightRule(pattern: checklistPrefixRegex, formattingRule: TextFormattingRule(key: .foregroundColor, value: dimColor)),
            HighlightRule(pattern: checkedLineRegex, formattingRules: [
                TextFormattingRule(key: .strikethroughStyle, value: NSUnderlineStyle.single.rawValue),
                TextFormattingRule(key: .foregroundColor, value: struckColor),
            ]),
        ]
    }

    /// Converts a leading `-` or `*` list marker (followed by whitespace) into a
    /// real bullet glyph as the user types. Same character count in and out, so the
    /// caller's existing cursor/selection offsets stay valid.
    ///
    /// Deliberately holds off converting while the marker might still become a
    /// checklist ("- [ ] task"): typing "- " already satisfies the bullet pattern
    /// before "[ ] " exists, so converting immediately would turn every checklist
    /// attempt into a bullet before its "[" was ever typed. Waiting for a character
    /// other than "[" to follow (or leaving it alone entirely while nothing follows
    /// yet) means a plain bullet's glyph appears one keystroke later — once its first
    /// content character is typed — instead of right after the marker's space.
    static func convertBulletMarkers(in text: String) -> String {
        let ns = text as NSString
        let fullRange = NSRange(location: 0, length: ns.length)
        guard fullRange.length > 0 else { return text }

        var result = text
        let matches = bulletMarkerRegex.matches(in: text, range: fullRange)
        for match in matches.reversed() {
            let matchEnd = match.range.location + match.range.length
            guard matchEnd < ns.length, ns.substring(with: NSRange(location: matchEnd, length: 1)) != "[" else { continue }

            let leadingWhitespace = match.range(at: 1)
            let markerRange = NSRange(location: leadingWhitespace.location + leadingWhitespace.length, length: 1)
            guard let swiftRange = Range(markerRange, in: result) else { continue }
            result.replaceSubrange(swiftRange, with: "•")
        }
        return result
    }
}
