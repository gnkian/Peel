import Foundation
import Testing
@testable import Peel

@MainActor
struct SafetyLimitsModelTests {
    @Test func firstSuccessfulLoadAfterInterruptedHistoryVisitConsumesAllowanceOnce() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        model.queue = QueueState(users: ["fixture_a", "fixture_b"])
        model.startBrowser(mode: .unfollow)
        model.profileDidLoad("fixture_a", requestID: model.browserRequestID)
        #expect(model.nextInBrowser())
        let interruptedRequest = model.browserRequestID
        model.previousInBrowser()
        model.profileDidLoad("fixture_b", requestID: interruptedRequest)
        model.profileDidLoad("fixture_a", requestID: model.browserRequestID)
        #expect(model.safetyLimits.reviewedCount == 1)
        #expect(!model.doneSet.contains("fixture_b"))
        #expect(model.nextInBrowser())
        model.profileDidLoad("fixture_b", requestID: model.browserRequestID)
        #expect(model.doneSet == ["fixture_a", "fixture_b"])
        #expect(model.safetyLimits.reviewedCount == 2)
        model.previousInBrowser()
        model.profileDidLoad("fixture_a", requestID: model.browserRequestID)
        #expect(model.nextInBrowser())
        model.profileDidLoad("fixture_b", requestID: model.browserRequestID)
        #expect(model.safetyLimits.reviewedCount == 2)
    }

    @Test func previousAccountDoesNotConsumeDailyAllowance() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        model.queue = QueueState(users: ["fixture_a", "fixture_b"], done: ["fixture_a"])
        model.startBrowser(mode: .unfollow, at: "fixture_a")
        #expect(model.nextInBrowser())
        model.profileDidLoad("fixture_b", requestID: model.browserRequestID)
        #expect(model.safetyLimits.reviewedCount == 1)
        model.previousInBrowser()
        model.profileDidLoad("fixture_a", requestID: model.browserRequestID)
        #expect(model.safetyLimits.reviewedCount == 1)
        #expect(model.nextInBrowser())
        model.profileDidLoad("fixture_b", requestID: model.browserRequestID)
        #expect(model.safetyLimits.reviewedCount == 1)
    }

    @Test func onlyCurrentSuccessfulUnfollowerProfilesCount() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        model.queue = QueueState(users: ["fixture_a", "fixture_b"])
        model.startBrowser(mode: .unfollow, at: "fixture_a")
        let oldRequest = model.browserRequestID
        #expect(model.safetyLimits.reviewedCount == 0)
        model.showBrowserUser("fixture_b")
        model.profileDidLoad("fixture_a", requestID: oldRequest)
        #expect(model.safetyLimits.reviewedCount == 0)
        model.profileDidLoad("fixture_b", requestID: model.browserRequestID)
        model.profileDidLoad("fixture_b", requestID: model.browserRequestID)
        #expect(model.safetyLimits.reviewedCount == 1)
        model.browserMode = .followers
        model.showBrowserUser("fixture_a")
        model.profileDidLoad("fixture_a", requestID: model.browserRequestID)
        #expect(model.safetyLimits.reviewedCount == 1)
        model.resetLists()
        #expect(model.safetyLimits.reviewedCount == 1)
        #expect((try await fixture.restoredModel()).safetyLimits.reviewedCount == 1)
    }

    @Test func configuredLimitEndsSessionAndBlocksAllUnfollowEntryPoints() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        let users = (0..<26).map { "fixture_\($0)" }
        model.queue = QueueState(users: users)
        model.startBrowser(mode: .unfollow)
        for user in users.prefix(24) {
            model.showBrowserUser(user)
            model.profileDidLoad(user, requestID: model.browserRequestID)
        }
        #expect(!model.showsSafetyLimitWarning)
        model.showBrowserUser(users[24])
        model.profileDidLoad(users[24], requestID: model.browserRequestID)
        #expect(model.showsSafetyLimitWarning)
        #expect(model.safetyLimits.isBlocked)
        #expect(model.instagramUser == nil)
        let endedRequest = model.browserRequestID
        model.startBrowser(mode: .unfollow)
        model.openInBrowser(users[25])
        #expect(!model.openNext())
        #expect(!model.nextInBrowser())
        model.previousInBrowser()
        model.showBrowserUser(users[25])
        model.profileDidLoad(users[25], requestID: endedRequest)
        #expect(model.instagramUser == nil)
        #expect(model.safetyLimits.reviewedCount == 25)
        #expect(model.doneSet.count == 25)

        model.safetyLimits.setDailyLimit(100)
        #expect(!model.safetyLimits.isBlocked)
        #expect(model.safetyLimits.isEnabled)
        model.startBrowser(mode: .unfollow, at: users[25])
        #expect(model.instagramUser == users[25])
        model.profileDidLoad(users[25], requestID: model.browserRequestID)
        #expect(model.safetyLimits.reviewedCount == 26)
    }
    @Test func massUnfollowNoticeRequiresAcknowledgementOnlyOnce() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        model.queue = QueueState(users: ["fixture_a"])
        model.requestMassUnfollow()
        #expect(model.showsSafetyIntroduction)
        #expect(model.instagramUser == nil)
        model.acknowledgeSafetyIntroduction()
        #expect(model.instagramUser == "fixture_a")
        #expect(model.safetyLimits.hasAcknowledgedIntroduction)
        model.instagramUser = nil
        model.requestMassUnfollow()
        #expect(!model.showsSafetyIntroduction)
        #expect(model.instagramUser == "fixture_a")
        #expect((try await fixture.restoredModel()).safetyLimits.hasAcknowledgedIntroduction)
    }
}
