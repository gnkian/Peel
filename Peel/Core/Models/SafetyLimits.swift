import Foundation
import Observation

/// A local review limit, not a count of verified Instagram unfollows.
/// History saturates at the largest selectable limit to keep storage bounded.
struct SafetyLimitsState: Codable, Equatable, Sendable {
    private(set) var isEnabled = true
    private(set) var dailyLimit = 25
    private(set) var reviewDay: Date?
    private(set) var reviewedUsers: [String] = []
    private(set) var lastWarnedLimit: Int?

    var isBlocked: Bool { isEnabled && reviewedUsers.count >= dailyLimit }

    var isValid: Bool {
        (25...100).contains(dailyLimit) && reviewedUsers.count <= 100
            && Set(reviewedUsers).count == reviewedUsers.count
            && reviewedUsers.allSatisfy { UsernameRules.valid($0) && UsernameRules.normalize($0) == $0 }
            && (reviewDay?.timeIntervalSinceReferenceDate.isFinite ?? reviewedUsers.isEmpty)
            && (lastWarnedLimit.map { (25...100).contains($0) } ?? true)
    }

    mutating func setDailyLimit(_ value: Int) {
        dailyLimit = min(100, max(25, value))
        if reviewedUsers.count < dailyLimit { lastWarnedLimit = nil }
    }

    mutating func setEnabled(_ enabled: Bool) {
        if enabled && !isEnabled { lastWarnedLimit = nil }
        isEnabled = enabled
    }

    mutating func refreshDay(on date: Date, calendar: Calendar) {
        guard reviewDay.map({ calendar.isDate($0, inSameDayAs: date) }) != true else { return }
        reviewDay = calendar.startOfDay(for: date)
        reviewedUsers = []
        lastWarnedLimit = nil
    }

    /// Repeated loads do not repeat the same acknowledged reminder.
    mutating func recordReview(_ username: String, on date: Date, calendar: Calendar) -> Bool {
        refreshDay(on: date, calendar: calendar)
        let user = UsernameRules.normalize(username)
        guard UsernameRules.valid(user) else { return false }
        if reviewedUsers.count < 100 && !reviewedUsers.contains(user) {
            reviewedUsers.append(user)
        }
        guard isEnabled, reviewedUsers.count >= dailyLimit, lastWarnedLimit != dailyLimit else { return false }
        lastWarnedLimit = dailyLimit
        return true
    }
}

@MainActor @Observable
final class SafetyLimitsStore {
    static let storageKey = "peel-safety-limits-v1"
    private(set) var hasAcknowledgedIntroduction: Bool
    private(set) var state: SafetyLimitsState
    private let defaults: UserDefaults
    private let isDemo: Bool
    private let now: () -> Date
    private let calendar: Calendar

    var isBlocked: Bool {
        guard let day = state.reviewDay, calendar.isDate(day, inSameDayAs: now()) else { return false }
        return state.isBlocked
    }
    var isEnabled: Bool { state.isEnabled }
    var dailyLimit: Int { state.dailyLimit }
    var reviewedCount: Int { state.reviewedUsers.count }

    init(defaults: UserDefaults = .standard, isDemo: Bool = false,
         now: @escaping () -> Date = Date.init, calendar: Calendar = .autoupdatingCurrent) {
        hasAcknowledgedIntroduction = !isDemo && defaults.bool(forKey: "peel-safety-introduction-acknowledged")
        self.defaults = defaults
        self.isDemo = isDemo
        self.now = now
        self.calendar = calendar
        if !isDemo, let data = defaults.data(forKey: Self.storageKey),
           let saved = try? JSONDecoder().decode(SafetyLimitsState.self, from: data), saved.isValid {
            state = saved
        } else {
            state = SafetyLimitsState()
        }
        refreshDay()
    }

    func reset() {
        state = SafetyLimitsState()
        hasAcknowledgedIntroduction = false
        if !isDemo {
            defaults.removeObject(forKey: Self.storageKey)
            defaults.removeObject(forKey: "peel-safety-introduction-acknowledged")
        }
    }

    func acknowledgeIntroduction() {
        hasAcknowledgedIntroduction = true
        if !isDemo { defaults.set(true, forKey: "peel-safety-introduction-acknowledged") }
    }

    func setDailyLimit(_ limit: Int) {
        update { $0.setDailyLimit(limit) }
    }

    func setEnabled(_ enabled: Bool) {
        update { $0.setEnabled(enabled) }
    }

    func refreshDay() {
        update { $0.refreshDay(on: now(), calendar: calendar) }
    }

    func recordReview(_ username: String) -> Bool {
        let before = state
        let shouldWarn = state.recordReview(username, on: now(), calendar: calendar)
        if state != before { save() }
        return shouldWarn
    }

    private func update(_ change: (inout SafetyLimitsState) -> Void) {
        let before = state
        change(&state)
        if state != before { save() }
    }

    private func save() {
        guard !isDemo, let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}
