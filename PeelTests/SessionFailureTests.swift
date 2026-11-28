import Foundation
import Testing
@testable import Peel

@MainActor
private final class MockSession: InstagramSessionServicing {
    var signOuts = 0
    func signOut() async { signOuts += 1 }
}

@MainActor
struct SessionFailureTests {
    @Test func loadingSampleNeverTouchesTheRealSessionOrConfirmsLogin() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let session = MockSession()
        let model = PeelModel(defaults: fixture.defaults, session: session)
        await model.reloadSavedData().value
        await model.importSampleArchive().value
        #expect(model.failure == nil)
        #expect(session.signOuts == 0)
        #expect(!model.instagramLoginConfirmed)
        #expect(model.sampleAccounts.count == 100)
    }

    @Test func liveLogoutPreservesListsAndReviewState() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let session = MockSession()
        let model = PeelModel(defaults: fixture.defaults, session: session)
        await model.reloadSavedData().value
        model.queue = QueueState(users: ["peel_a"], done: ["peel_a"])
        model.instagramLoginConfirmed = true
        await model.signOut()
        #expect(session.signOuts == 1)
        #expect(!model.instagramLoginConfirmed)
        #expect(model.queue.done == ["peel_a"])
    }
}
