import CoreGraphics
import Foundation
import Testing
@testable import ScreenInkCore

@Suite struct MouseButtonTests {
    @Test func defaultsBindSideButtons() {
        let map = MouseButtonMap.defaults
        #expect(map.tool(forButton: 4) == .pen)
        #expect(map.tool(forButton: 3) == .rectangle)
        #expect(map.tool(forButton: 2) == nil)
    }

    @Test func mapRoundTripsThroughCodable() throws {
        let data = try JSONEncoder().encode(MouseButtonMap.defaults)
        #expect(try JSONDecoder().decode(MouseButtonMap.self, from: data) == .defaults)
    }
}
