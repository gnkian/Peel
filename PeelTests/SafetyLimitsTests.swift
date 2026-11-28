import Foundation
import Testing
@testable import Peel

struct SafetyLimitsTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return calendar
    }
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func defaultsAndPresetBounds() {
        var state = SafetyLimitsState()
        #expect(state.isEnabled)
        #expect(state.dailyLimit == 25)
        state.setDailyLimit(100)
        #expect(state.dailyLimit == 100)
        state.setDailyLimit(Int.max)
        #expect(state.dailyLimit == 100)
        state.setDailyLimit(Int.min)
        #expect(state.dailyLimit == 25)
    }

    @Test func reminderCountsUniqueProfilesAndAppearsOnceAtThreshold() {
        var state = SafetyLimitsState()
        for index in 0..<24 {
            let didWarn1 = state.recordReview("fixture_\(index)", on: day, calendar: calendar)
            #expect(!didWarn1)
        }
        let didWarn2 = state.recordReview("fixture_0", on: day, calendar: calendar)
        #expect(!didWarn2)
        #expect(state.reviewedUsers.count == 24)
        let didWarn3 = state.recordReview("fixture_24", on: day, calendar: calendar)
        #expect(didWarn3)
        let didWarn4 = state.recordReview("fixture_25", on: day, calendar: calendar)
        #expect(!didWarn4)
        let didWarn5 = state.recordReview("bad/name", on: day, calendar: calendar)
        #expect(!didWarn5)
        #expect(state.reviewedUsers.count == 26)
    }

    @Test func disablingKeepsCountAndReenablingRestoresReminder() {
        var state = SafetyLimitsState()
        state.setEnabled(false)
        for index in 0..<30 {
            let didWarn6 = state.recordReview("fixture_\(index)", on: day, calendar: calendar)
            #expect(!didWarn6)
        }
        #expect(state.reviewedUsers.count == 30)
        state.setEnabled(true)
        let didWarn7 = state.recordReview("fixture_0", on: day, calendar: calendar)
        #expect(didWarn7)
    }

    @Test func localDayRolloverResetsUsageAndWarning() throws {
        var state = SafetyLimitsState()
        for index in 0..<25 { _ = state.recordReview("fixture_\(index)", on: day, calendar: calendar) }
        let tomorrow = try #require(calendar.date(byAdding: .day, value: 1, to: day))
        state.refreshDay(on: tomorrow, calendar: calendar)
        #expect(state.reviewedUsers.isEmpty)
        #expect(state.lastWarnedLimit == nil)
        #expect(state.isEnabled)
        #expect(state.dailyLimit == 25)
    }

    @Test func largerPresetBeforeStartingAndHistoryIsBounded() {
        var state = SafetyLimitsState()
        state.setDailyLimit(100)
        for index in 0..<99 {
            let didWarn8 = state.recordReview("fixture_\(index)", on: day, calendar: calendar)
            #expect(!didWarn8)
        }
        let didWarn9 = state.recordReview("fixture_99", on: day, calendar: calendar)
        #expect(didWarn9)
        for index in 100..<200 {
            let didWarn10 = state.recordReview("fixture_\(index)", on: day, calendar: calendar)
            #expect(!didWarn10)
        }
        #expect(state.reviewedUsers.count == 100)
    }

    @MainActor @Test func settingsAndUsageSurviveRelaunchAndDemoIsIsolated() throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let live = SafetyLimitsStore(defaults: fixture.defaults, now: { day }, calendar: calendar)
        live.setDailyLimit(75)
        live.setEnabled(false)
        _ = live.recordReview("fixture_a")
        let restored = SafetyLimitsStore(defaults: fixture.defaults, now: { day }, calendar: calendar)
        #expect(restored.dailyLimit == 75)
        #expect(!restored.isEnabled)
        #expect(restored.reviewedCount == 1)
        let demo = SafetyLimitsStore(defaults: fixture.defaults, isDemo: true, now: { day }, calendar: calendar)
        #expect(demo.dailyLimit == 25)
        #expect(demo.isEnabled)
        demo.setDailyLimit(100)
        demo.setEnabled(false)
        let unchanged = SafetyLimitsStore(defaults: fixture.defaults, now: { day }, calendar: calendar)
        #expect(unchanged.dailyLimit == 75)
        #expect(unchanged.reviewedCount == 1)
    }

    @MainActor @Test func corruptSettingsFallBackToEnabledConservativeDefault() throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        fixture.defaults.set(Data("{broken".utf8), forKey: SafetyLimitsStore.storageKey)
        let store = SafetyLimitsStore(defaults: fixture.defaults, now: { day }, calendar: calendar)
        #expect(store.isEnabled)
        #expect(store.dailyLimit == 25)
    }
    @MainActor @Test func raisingLimitUnlocksAndLoweringItBlocksAgainAcrossRelaunch() throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let store = SafetyLimitsStore(defaults: fixture.defaults, now: { day }, calendar: calendar)
        for index in 0..<25 { _ = store.recordReview("fixture_\(index)") }
        #expect(store.isBlocked)
        store.setDailyLimit(100)
        #expect(!store.isBlocked)
        #expect(store.reviewedCount == 25)
        let restored = SafetyLimitsStore(defaults: fixture.defaults, now: { day }, calendar: calendar)
        #expect(!restored.isBlocked)
        restored.setDailyLimit(25)
        #expect(restored.isBlocked)
        #expect(SafetyLimitsStore(defaults: fixture.defaults, now: { day }, calendar: calendar).isBlocked)
        restored.setDailyLimit(100)
        #expect(!restored.isBlocked)
        restored.setEnabled(false)
        #expect(!restored.isBlocked)
        let tomorrow = try #require(calendar.date(byAdding: .day, value: 1, to: day))
        let nextDay = SafetyLimitsStore(defaults: fixture.defaults, now: { tomorrow }, calendar: calendar)
        nextDay.setEnabled(true)
        #expect(!nextDay.isBlocked)
        #expect(nextDay.reviewedCount == 0)
        #expect(nextDay.dailyLimit == 100)
    }

    @MainActor @Test func introductionAcknowledgementPersistsAndDemoDoesNotWriteIt() throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let demo = SafetyLimitsStore(defaults: fixture.defaults, isDemo: true)
        demo.acknowledgeIntroduction()
        let live = SafetyLimitsStore(defaults: fixture.defaults)
        #expect(!live.hasAcknowledgedIntroduction)
        live.acknowledgeIntroduction()
        #expect(SafetyLimitsStore(defaults: fixture.defaults).hasAcknowledgedIntroduction)
    }
}
