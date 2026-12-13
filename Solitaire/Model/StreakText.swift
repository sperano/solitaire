import Foundation

/// The status bar's win-streak item: the current and the longest streak of the draw mode in play.
enum StreakText {
    /// What the status bar shows next to the flame, e.g. `2 / 5`.
    static func shown(current: Int, longest: Int) -> String {
        String(
            localized: "\(current) / \(longest)",
            comment: "Status bar: the current win streak / the longest win streak"
        )
    }

    /// What VoiceOver reads for the item.
    static func spoken(current: Int, longest: Int) -> String {
        String(
            localized: "Win streak \(current), longest \(longest)",
            comment: "Spoken win streaks of the draw mode in play"
        )
    }
}
