import Foundation
import Testing
@testable import Peel

@MainActor
private final class ResetSession: InstagramSessionServicing {
    var signOuts = 0
    func signOut() async { signOuts += 1 }
}

@MainActor
struct HardResetTests {
    @Test(arguments: [false, true])
    func failedResetDuringStartupRestoresSavedWorkspace(commitFails: Bool) async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let store = MockProgressStore()
        try store.save(SavedSnapshot(queue: QueueState(users: ["personal"]),
                                     preferences: SavedSnapshot.empty.preferences))
        let savedBytes = store.bytes.2
        store.failWrites = commitFails
        let model = PeelModel(defaults: fixture.defaults, progressStore: store,
            temporaryExports: TemporaryExportStore(temporaryDirectory: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        let startup = model.reloadSavedData()
        #expect(model.isRestoring)
        do {
            try await model.hardReset {
                if !commitFails { throw PeelError.persistence }
            }
            Issue.record("Expected the injected reset failure")
        } catch {
            #expect(error as? PeelError == .persistence)
        }
        await startup.value
        #expect(!model.isRestoring)
        #expect(model.canEditLists)
        #expect(model.queue.users == ["personal"])
        #expect(store.bytes.2 == savedBytes)
    }

    @Test func resetClearsSavedStateLoginSettingsAndFirstLaunchAcknowledgement() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let session = ResetSession()
        let model = PeelModel(defaults: fixture.defaults, session: session,
            temporaryExports: TemporaryExportStore(temporaryDirectory: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        await model.reloadSavedData().value
        model.queue = QueueState(users: ["apple"], done: ["apple"])
        model.excluded = ["apple"]
        model.instagramLoginConfirmed = true
        model.safetyLimits.setDailyLimit(100)
        model.safetyLimits.setEnabled(false)
        model.safetyLimits.acknowledgeIntroduction()
        var cacheCleared = false
        try await model.hardReset { cacheCleared = true }
        #expect(cacheCleared)
        #expect(session.signOuts == 1)
        #expect(model.queue.users.isEmpty)
        #expect(model.excluded.isEmpty)
        #expect(!model.instagramLoginConfirmed)
        for key in [DefaultsProgressStore.queueKey, DefaultsProgressStore.preferencesKey,
                    DefaultsProgressStore.checkpointKey, SafetyLimitsStore.storageKey,
                    "peel-safety-introduction-acknowledged", "peel-instagram-login-confirmed"] {
            #expect(fixture.defaults.object(forKey: key) == nil)
        }
        let restored = try await fixture.restoredModel()
        #expect(restored.queue.users.isEmpty)
        #expect(restored.safetyLimits.isEnabled)
        #expect(restored.safetyLimits.dailyLimit == 25)
        #expect(!restored.safetyLimits.hasAcknowledgedIntroduction)
        #expect(!restored.instagramLoginConfirmed)
    }

    @Test func failedCacheResetPreservesListsAndAcknowledgements() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = PeelModel(defaults: fixture.defaults,
            temporaryExports: TemporaryExportStore(temporaryDirectory: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        await model.reloadSavedData().value
        model.queue = QueueState(users: ["apple"])
        model.safetyLimits.acknowledgeIntroduction()
        do {
            try await model.hardReset { throw PeelError.persistence }
            Issue.record("Expected a reset failure")
        } catch {
            #expect(model.queue.users == ["apple"])
            #expect(model.safetyLimits.hasAcknowledgedIntroduction)
            let restored = try await fixture.restoredModel()
            #expect(restored.queue.users == ["apple"])
        }
    }

    @Test func confirmedResetClearsSampleProvenanceAndRealLogin() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = PeelModel(defaults: fixture.defaults,
            temporaryExports: TemporaryExportStore(temporaryDirectory: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
        await model.reloadSavedData().value
        await model.importSampleArchive().value
        try #require(model.failure == nil)
        try #require(!model.sampleAccounts.isEmpty)
        model.instagramLoginConfirmed = true
        try await model.hardReset {}
        #expect(model.sampleAccounts.isEmpty)
        #expect(!model.instagramLoginConfirmed)
        #expect((try await fixture.restoredModel()).queue.users.isEmpty)
    }
    @Test func resetRemovesUnsharedTemporaryExportsAndProtectsActiveConsumers() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let exports = TemporaryExportStore(temporaryDirectory: directory)
        let model = PeelModel(defaults: fixture.defaults, temporaryExports: exports)
        await model.reloadSavedData().value
        let unshared = try #require(model.exportFile())
        let shared = try #require(model.exportFile())
        let finish = model.beginExportSharing(shared)
        try await model.hardReset {}
        #expect(!FileManager.default.fileExists(atPath: unshared.path))
        #expect(FileManager.default.fileExists(atPath: shared.path))
        finish()
        #expect(!FileManager.default.fileExists(atPath: shared.path))
    }

}
