import CoreGraphics

/// Which tool each extra mouse button starts, keyed by `NSEvent.buttonNumber`.
/// Stored as data so a Settings pane can rebind them (PLAN.md §5).
public struct MouseButtonMap: Codable, Hashable, Sendable {
    public var bindings: [Int: ToolKind]

    public init(bindings: [Int: ToolKind]) {
        self.bindings = bindings
    }

    public func tool(forButton button: Int) -> ToolKind? {
        bindings[button]
    }

    /// Measured on an MX Master 3S: the upper side button (Forward) is 4, the lower (Back) is 3.
    public static let defaults = MouseButtonMap(bindings: [4: .pen, 3: .rectangle])
}
