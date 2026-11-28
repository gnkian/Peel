import Foundation
import Testing
@testable import Peel

@MainActor
struct SampleArchiveTests {
    @Test func replacingExistingListsRequiresConfirmationAndCanBeRepeated() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        model.queue = QueueState(users: ["personal"], done: ["personal"])
        model.excluded = ["personal"]
        await model.importSampleArchive().value
        #expect(model.failure?.error == .invalidBackup)
        #expect(model.queue.users == ["personal"])
        #expect(model.queue.done == ["personal"])
        #expect(model.excluded == ["personal"])
        await model.importSampleArchive(replacingExisting: true).value
        #expect(model.failure == nil)
        #expect(model.queue.users.count == 60)
        #expect(model.excluded.isEmpty)
        model.markReviewed("apple", mode: .unfollow)
        await model.importSampleArchive(replacingExisting: true).value
        let restored = try await fixture.restoredModel()
        #expect(restored.queue.users.count == 60)
        #expect(restored.queue.done.isEmpty)
        #expect(!restored.instagramLoginConfirmed)
    }

    @Test func failedConfirmedReplacementPreservesExistingSavedData() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let store = MockProgressStore()
        let model = PeelModel(defaults: fixture.defaults, progressStore: store)
        await model.reloadSavedData().value
        model.queue = QueueState(users: ["personal"], done: ["personal"])
        let before = store.bytes.2
        store.failWrites = true
        await model.importSampleArchive(replacingExisting: true).value
        #expect(model.failure?.error == .persistence)
        #expect(model.queue.users == ["personal"])
        #expect(model.queue.done == ["personal"])
        #expect(model.sampleAccounts.isEmpty)
        #expect(store.bytes.2 == before)
        store.failWrites = false
        await model.importSampleArchive(replacingExisting: true).value
        #expect(model.failure == nil)
        #expect(model.queue.users.count == 60)
    }

    @Test func emptyWorkspaceLoadsAndPersistsWithoutConfirmingLogin() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        #expect(model.canReceiveSampleLists)
        await model.importSampleArchive().value
        #expect(model.failure == nil)
        #expect(!model.instagramLoginConfirmed)
        #expect(model.canEvaluateLists)
        let restored = try await fixture.restoredModel()
        #expect(restored.queue.users == model.queue.users)
        #expect(restored.followingNames == model.followingNames)
        #expect(restored.followerNames == model.followerNames)
        #expect(restored.sampleAccounts == model.sampleAccounts)
        #expect(!restored.instagramLoginConfirmed)
    }

    @Test func importedSampleContainsOneHundredCompanyAccounts() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        await model.importSampleArchive().value
        #expect(model.failure == nil)
        #expect(Set(model.followingNames + model.followerNames).count == 100)
        #expect(model.sampleAccounts.count == 100)
        #expect(model.queue.users.count == 60)
        #expect(model.queue.done.isEmpty)
        #expect(model.mutualUsers.count == 20)
        #expect(model.reverseUsers.count == 20)
        #expect(model.excluded.isEmpty)
        #expect(model.nonMutualReviewed.isEmpty)
        #expect(model.mutualReviewed.isEmpty)
    }

    @Test func bundledArchiveUsesProductionParser() async throws {
        let url = try #require(Bundle(for: PeelModel.self).url(forResource: "Peel-Sample-Archive", withExtension: "zip"))
        let files = try InstagramZIPReader.extractLists(from: Data(contentsOf: url))
        #expect(Set(files.map { $0.0 }) == [
            "connections/followers_and_following/followers_1.json",
            "connections/followers_and_following/following.json"
        ])
        for (_, data) in files {
            _ = try JSONSerialization.jsonObject(with: data)
        }
        let result = try await ImportService().importZIP(url)
        let following = Set(result.following)
        let followers = Set(result.followers)
        #expect(result.following.count == 80)
        #expect(result.followers.count == 40)
        #expect(following.count == 80)
        #expect(followers.count == 40)
        #expect(following.union(followers).count == 100)
        #expect(following.intersection(followers).count == 20)
        #expect(following.subtracting(followers).count == 60)
        #expect(followers.subtracting(following).count == 20)
        #expect(Set(["apple", "google", "meta", "microsoft", "nvidia", "openai", "github", "adobe", "spotify", "figma"]).isSubset(of: following.union(followers)))
    }

    @Test func sampleAvatarsUseTheNormalProfilePhotoLoader() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let demo = try await fixture.restoredModel()
        await demo.importSampleArchive().value
        try #require(demo.failure == nil)
        let page = Data(#"<meta property="og:image" content="https://cdninstagram.com/fixture.png">"#.utf8)
        let png = try #require(Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aWQAAAABJRU5ErkJggg=="))
        let names = Set(demo.followingNames + demo.followerNames)
        #expect(names.count == 100)
        let replies: [MockHTTPClient.Reply] = names.flatMap { _ in [.data(page), .data(png)] }
        let mock = MockHTTPClient(replies)
        let store = InstagramAvatarStore(client: mock)
        for username in names {
            let avatar = InstagramAvatar(username: username, allowsNetwork: true, store: store)
            await avatar.load()
            #expect(store.image(for: username) != nil)
            await avatar.retry() // Already loaded photos reuse the normal memory cache.
        }
        #expect(await mock.requests == 200)
        #expect(store.images.count == 100)
        #expect(store.failures.isEmpty)
        let requests = await mock.recordedRequests
        let profileURLs = Set(requests.compactMap { $0.request.url }.filter { $0.host == "www.instagram.com" })
        #expect(profileURLs == Set(names.compactMap { InstagramEndpoints.profile($0) }))
    }

    @Test func reloadStartsWithFreshProgressWithoutChangingLoginOrSafetyLimits() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        model.instagramLoginConfirmed = true
        model.safetyLimits.setDailyLimit(100)
        model.safetyLimits.setEnabled(false)
        _ = model.safetyLimits.recordReview("personal")
        let before = fixture.defaults.data(forKey: SafetyLimitsStore.storageKey)
        await model.importSampleArchive().value
        try #require(model.failure == nil)
        model.markReviewed("apple", mode: .unfollow)
        model.toggleExclude("google")
        await model.importSampleArchive(replacingExisting: true).value
        try #require(model.failure == nil)
        #expect(model.queue.done.isEmpty)
        #expect(model.excluded.isEmpty)
        #expect(model.instagramLoginConfirmed)
        #expect(fixture.defaults.data(forKey: SafetyLimitsStore.storageKey) == before)
    }

    @Test func sampleProgressBackupAndRestoreKeepProvenanceAndAllowNormalReview() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        await model.importSampleArchive().value
        try #require(model.failure == nil)
        model.markReviewed("apple", mode: .unfollow)
        model.toggleExclude("google")
        model.markReviewed(model.mutualUsers[0], mode: .mutual)
        let backup = try #require(model.exportFile())
        defer { model.discardUnsharedExport(backup) }
        model.resetLists()
        #expect(model.sampleAccounts.isEmpty)
        await model.restore(backup).value
        #expect(model.failure == nil)
        #expect(model.sampleAccounts.count == 100)
        #expect(model.doneSet.contains("apple"))
        #expect(model.excluded.contains("google"))
        #expect(model.mutualReviewed.count == 1)
        let restored = try await fixture.restoredModel()
        restored.instagramLoginConfirmed = true
        for mode in [ReviewMode.unfollow, .followers, .mutual] {
            restored.startBrowser(mode: mode)
            #expect(restored.instagramUser != nil)
        }
        restored.openInBrowser("apple")
        restored.showBrowserUser("apple")
        #expect(restored.instagramUser == "apple")
        #expect(restored.failure == nil)
    }

    @Test func sampleNeverReplacesPersonalExclusionsWithoutConfirmation() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        model.excluded = ["personal"]
        let before = fixture.defaults.data(forKey: DefaultsProgressStore.checkpointKey)
        await model.importSampleArchive().value
        #expect(model.failure?.error == .invalidBackup)
        #expect(model.excluded == ["personal"])
        #expect(fixture.defaults.data(forKey: DefaultsProgressStore.checkpointKey) == before)
    }

    @Test func failedEmptyWorkspaceSaveCanBeRetriedWithoutPublishingSample() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let store = MockProgressStore()
        let model = PeelModel(defaults: fixture.defaults, progressStore: store)
        await model.reloadSavedData().value
        store.failWrites = true
        await model.importSampleArchive().value
        #expect(model.failure?.error == .persistence)
        #expect(model.queue.users.isEmpty)
        #expect(model.sampleAccounts.isEmpty)
        #expect(store.bytes.2 == nil)
        store.failWrites = false
        await model.importSampleArchive().value
        #expect(model.failure == nil)
        #expect(model.queue.users.count == 60)
    }

    @Test func resetClearsProvenanceButDoesNotChangeConfirmedLogin() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        await model.importSampleArchive().value
        try #require(model.failure == nil)
        model.instagramLoginConfirmed = true
        model.resetLists()
        #expect(model.sampleAccounts.isEmpty)
        #expect(model.canReceiveSampleLists)
        #expect(model.instagramLoginConfirmed)
        #expect((try await fixture.restoredModel()).sampleAccounts.isEmpty)
    }

    @Test func restoringOrCorruptWorkspaceCannotBeReplacedEvenWithConfirmation() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        fixture.defaults.set(Data("{broken".utf8), forKey: DefaultsProgressStore.queueKey)
        let model = PeelModel(defaults: fixture.defaults)
        #expect(!model.canReceiveSampleLists)
        await model.reloadSavedData().value
        await model.importSampleArchive(replacingExisting: true).value
        #expect(model.queue.users.isEmpty)
        #expect(model.sampleAccounts.isEmpty)
        #expect(fixture.defaults.data(forKey: DefaultsProgressStore.queueKey) == Data("{broken".utf8))
    }

    @Test func sampleBrowserUsesNormalReviewCountingAndPreservesRealLogin() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        await model.importSampleArchive().value
        try #require(model.failure == nil)
        model.instagramLoginConfirmed = true
        let before = fixture.defaults.data(forKey: SafetyLimitsStore.storageKey)
        model.requestMassUnfollow()
        model.openNext()
        model.startBrowser(mode: .mutual)
        let user = try #require(model.instagramUser)
        #expect(!model.browserHistory.isEmpty)
        #expect(model.failure == nil)
        #expect(model.instagramLoginConfirmed)
        #expect(fixture.defaults.data(forKey: SafetyLimitsStore.storageKey) == before)
        model.startBrowser(mode: .unfollow, at: "apple")
        model.profileDidLoad("apple", requestID: model.browserRequestID)
        #expect(model.doneSet.contains("apple"))
        #expect(model.safetyLimits.reviewedCount == 1)
        #expect(user != "")
    }

    @Test(arguments: [ReviewMode.unfollow, .followers, .mutual])
    func samplePresetUsesNormalBrowserAndPersistenceWithoutConfirmingLogin(mode: ReviewMode) async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let importer = ControlledImporter()
        let model = PeelModel(defaults: fixture.defaults, importer: importer)
        await model.reloadSavedData().value
        let task = model.importSampleArchive()
        let deadline = ContinuousClock.now.advanced(by: .seconds(3))
        while await importer.count < 1, ContinuousClock.now < deadline { await Task.yield() }
        try #require(await importer.count == 1)
        await importer.finish(0, following: ["apple", "google"], followers: ["google", "meta"])
        await task.value
        try #require(model.failure == nil)
        #expect(!model.instagramLoginConfirmed)
        model.startBrowser(mode: mode)
        let user = try #require(model.instagramUser)
        let request = model.browserRequestID
        model.profileDidLoad(user, requestID: request)
        #expect(model.reviewed(mode).contains(user))
        #expect(model.instagramUser == user)
        #expect(model.browserRequestID == request)
        #expect(model.failure == nil)
        #expect(!model.instagramLoginConfirmed)
        #expect(model.safetyLimits.reviewedCount == (mode == .unfollow ? 1 : 0))
        let restored = try await fixture.restoredModel()
        #expect(restored.reviewed(mode).contains(user))
        #expect(restored.sampleAccounts == model.sampleAccounts)
        #expect(!restored.instagramLoginConfirmed)
    }

    @Test(arguments: [false, true])
    func activeImportOrStaleCompletionCannotReplacePersonalWorkspace(cancelSample: Bool) async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let importer = ControlledImporter()
        let model = PeelModel(defaults: fixture.defaults, importer: importer)
        await model.reloadSavedData().value
        model.queue = QueueState(users: ["personal"])
        let before = fixture.defaults.data(forKey: DefaultsProgressStore.checkpointKey)
        let task = cancelSample ? model.importSampleArchive(replacingExisting: true)
            : model.importZIP(URL(fileURLWithPath: "/pending.zip"))
        let deadline = ContinuousClock.now.advanced(by: .seconds(3))
        while await importer.count < 1, ContinuousClock.now < deadline { await Task.yield() }
        try #require(await importer.count == 1)
        if !cancelSample {
            await model.importSampleArchive(replacingExisting: true).value
            #expect(await importer.count == 1)
        }
        model.cancelOperation()
        await importer.finish(0, following: ["stale"])
        await task.value
        #expect(model.queue.users == ["personal"])
        #expect(model.sampleAccounts.isEmpty)
        #expect(fixture.defaults.data(forKey: DefaultsProgressStore.checkpointKey) == before)
    }

    @Test(arguments: ["invalid/name", ""])
    func invalidSampleImportPreservesSavedWorkspace(invalidName: String) async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let importer = ControlledImporter()
        let model = PeelModel(defaults: fixture.defaults, importer: importer)
        await model.reloadSavedData().value
        model.queue = QueueState(users: ["personal"], done: ["personal"])
        let before = fixture.defaults.data(forKey: DefaultsProgressStore.checkpointKey)
        let task = model.importSampleArchive(replacingExisting: true)
        let deadline = ContinuousClock.now.advanced(by: .seconds(3))
        while await importer.count < 1, ContinuousClock.now < deadline { await Task.yield() }
        try #require(await importer.count == 1)
        await importer.finish(0, following: [invalidName])
        await task.value
        #expect(model.failure?.error == .invalidBackup)
        #expect(model.queue.done == ["personal"])
        #expect(model.sampleAccounts.isEmpty)
        #expect(fixture.defaults.data(forKey: DefaultsProgressStore.checkpointKey) == before)
    }

    @Test(arguments: [PeelError.unreadableFile, .invalidArchive])
    func unreadableOrMalformedSamplePreservesPersonalData(error: PeelError) async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let importer = ControlledImporter()
        let model = PeelModel(defaults: fixture.defaults, importer: importer)
        await model.reloadSavedData().value
        model.queue = QueueState(users: ["personal"], done: ["personal"])
        model.instagramLoginConfirmed = true
        let before = fixture.defaults.data(forKey: DefaultsProgressStore.checkpointKey)
        let task = model.importSampleArchive(replacingExisting: true)
        let deadline = ContinuousClock.now.advanced(by: .seconds(3))
        while await importer.count < 1, ContinuousClock.now < deadline { await Task.yield() }
        try #require(await importer.count == 1)
        await importer.fail(0, error: error)
        await task.value
        #expect(model.failure?.error == error)
        #expect(model.queue.done == ["personal"])
        #expect(model.instagramLoginConfirmed)
        #expect(model.sampleAccounts.isEmpty)
        #expect(fixture.defaults.data(forKey: DefaultsProgressStore.checkpointKey) == before)
    }

    @Test func legacySampleSaveAndBackupWithoutProvenanceRemainProtected() async throws {
        let fixture = try ModelFixture()
        defer { fixture.cleanUp() }
        let model = try await fixture.restoredModel()
        await model.importSampleArchive().value
        try #require(model.failure == nil)
        var legacy = model.snapshot
        legacy.preferences.sampleAccounts = nil
        let store = MockProgressStore()
        try store.save(legacy)
        let restored = PeelModel(defaults: fixture.defaults, progressStore: store)
        await restored.reloadSavedData().value
        #expect(restored.sampleAccounts.count == 100)
        let file = ProgressFile(exportedAt: "legacy", state: legacy.queue,
            importedFollowing: legacy.preferences.following, importedFollowers: legacy.preferences.followers)
        let decoded = try SavedStateValidator.backup(file, merging: .empty)
        #expect(decoded.sampleAccounts.count == 100)
        let oldPersonal = try JSONDecoder().decode(ProgressFile.self, from: LegacyFixtures.backup)
        #expect(try SavedStateValidator.backup(oldPersonal, merging: .empty).sampleAccounts.isEmpty)
    }
}
