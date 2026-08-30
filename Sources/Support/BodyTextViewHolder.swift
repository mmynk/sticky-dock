import AppKit

/// Holds a live reference to the note body's `NSTextView` for use from `.onChange`
/// callbacks outside `HighlightedTextEditor`'s `.introspect` closure. Deliberately a
/// plain class held via `@State`, not `@State private var bodyTextView: NSTextView?`
/// directly: `.introspect` runs synchronously inside `HighlightedTextEditor`'s own
/// `updateNSView`, i.e. during SwiftUI's render pass for that view, and writing
/// `@State` from there was silently dropped rather than merely delayed — every
/// `.onChange(of: bodyText)` callback observed it as nil, even on the very first
/// keystroke. A plain class instance's stored property isn't tracked by SwiftUI's
/// state/render machinery at all, so mutating it here carries none of that risk.
final class BodyTextViewHolder {
    weak var textView: NSTextView?
}
