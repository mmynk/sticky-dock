import Foundation

/// Detects that the user just pressed Return at the end of a bullet, numbered, or
/// checklist item, and says what edit continues (or exits) the list. Deliberately
/// pure detection logic with no NSTextView involved: the caller applies the result
/// via the real `NSTextView.insertText(_:replacementRange:)`, not by mutating the
/// `bodyText` string directly. An earlier version computed the full replacement
/// string and a target cursor offset, then tried to force the cursor there after the
/// fact — but `HighlightedTextEditor`'s `updateNSView` unconditionally re-applies
/// whatever selection its coordinator last captured, so that approach meant fighting
/// its selection-restoration after every render pass. Going through `insertText`
/// instead makes this a normal AppKit edit: the cursor advances correctly on its own,
/// and the coordinator's own selection tracking stays correct with no restore to win.
enum MarkdownListContinuation {
    enum Action {
        /// Insert this text at the current cursor position.
        case insert(String)
        /// Delete this range (in the *new* string's coordinates) to exit the list.
        case exitList(NSRange)
    }

    private static let checklistLineRegex = try! NSRegularExpression(pattern: "^([ \\t]*)-([ \\t]\\[[ xX]\\][ \\t]+)(.*)$")
    private static let bulletLineRegex = try! NSRegularExpression(pattern: "^([ \\t]*)([•\\-*])([ \\t]+)(.*)$")
    private static let numberedLineRegex = try! NSRegularExpression(pattern: "^([ \\t]*)(\\d+)\\.([ \\t]+)(.*)$")

    /// `old`/`new` are the body text immediately before/after the keystroke that
    /// triggered this. Returns nil unless `new` is `old` with exactly one `\n`
    /// inserted at the end of a list line (i.e. a plain Return in a list item with
    /// nothing selected).
    static func handleReturn(old: String, new: String) -> Action? {
        guard new.count == old.count + 1 else { return nil }

        var oldIdx = old.startIndex
        var newIdx = new.startIndex
        while oldIdx < old.endIndex, newIdx < new.endIndex, old[oldIdx] == new[newIdx] {
            oldIdx = old.index(after: oldIdx)
            newIdx = new.index(after: newIdx)
        }
        guard newIdx < new.endIndex, new[newIdx] == "\n" else { return nil }
        let insertionOffset = old.distance(from: old.startIndex, to: oldIdx)

        let oldNS = old as NSString
        let lineRange = oldNS.lineRange(for: NSRange(location: insertionOffset, length: 0))
        let lineEnd = lineRange.location + lineRange.length
        let trailingNewline = lineEnd > lineRange.location && oldNS.substring(with: NSRange(location: lineEnd - 1, length: 1)) == "\n"
        let contentEnd = trailingNewline ? lineEnd - 1 : lineEnd
        // Only continue a list when Return was pressed at the end of the line (no
        // trailing text after the cursor on that line).
        guard insertionOffset == contentEnd else { return nil }

        let line = oldNS.substring(with: lineRange) as NSString
        let lineFullRange = NSRange(location: 0, length: line.length)

        let continuation: String
        let isEmptyItem: Bool

        if let match = checklistLineRegex.firstMatch(in: line as String, range: lineFullRange) {
            let leading = line.substring(with: match.range(at: 1))
            let content = line.substring(with: match.range(at: 3))
            isEmptyItem = content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            continuation = "\(leading)- [ ] "
        } else if let match = bulletLineRegex.firstMatch(in: line as String, range: lineFullRange) {
            let leading = line.substring(with: match.range(at: 1))
            let marker = line.substring(with: match.range(at: 2))
            let content = line.substring(with: match.range(at: 4))
            isEmptyItem = content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            continuation = "\(leading)\(marker) "
        } else if let match = numberedLineRegex.firstMatch(in: line as String, range: lineFullRange) {
            let leading = line.substring(with: match.range(at: 1))
            let number = Int(line.substring(with: match.range(at: 2))) ?? 0
            let content = line.substring(with: match.range(at: 4))
            isEmptyItem = content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            continuation = "\(leading)\(number + 1). "
        } else {
            return nil
        }

        if isEmptyItem {
            let deleteRange = NSRange(location: lineRange.location, length: insertionOffset - lineRange.location + 1)
            return .exitList(deleteRange)
        } else {
            return .insert(continuation)
        }
    }
}
