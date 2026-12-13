import XCTest
@testable import Solitaire

final class StreakTextTests: XCTestCase {
    private static let current = 2
    private static let longest = 5

    func testShownPutsTheCurrentStreakFirst() {
        XCTAssertEqual(StreakText.shown(current: Self.current, longest: Self.longest), "2 / 5")
    }

    func testSpokenNamesBothStreaks() {
        XCTAssertEqual(
            StreakText.spoken(current: Self.current, longest: Self.longest),
            "Win streak 2, longest 5"
        )
    }
}
