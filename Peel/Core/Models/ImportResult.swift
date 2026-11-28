import Foundation

struct ImportResult: Sendable {
    var following: [String]
    var followers: [String]
}

struct SavedSnapshot: Codable, Sendable {
    var queue: QueueState
    var preferences: PeelPreferences

    // Recognise the previously shipped sample relationships when older saves lack provenance.
    var sampleAccounts: Set<String> {
        let marked = Set(preferences.sampleAccounts ?? [])
        let accounts = PeelDemoAccounts.usernames
        let following = Set(accounts.prefix(60) + accounts[60..<80])
        let followers = Set(accounts.suffix(20) + accounts[60..<80])
        if Set(preferences.following) == following && Set(preferences.followers) == followers {
            return marked.union(accounts)
        }
        return marked
    }

    static var empty: SavedSnapshot {
        SavedSnapshot(queue: QueueState(), preferences: PeelPreferences(
            excluded: [], nonMutualReviewed: [], mutualReviewed: [],
            followers: [], following: []))
    }
}
