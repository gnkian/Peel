import SwiftUI

@main struct PeelApp: App {
    @State private var updateChecker = ReleaseUpdateChecker()

    var body: some Scene {
        WindowGroup {
            PeelTabs(onHardReset: {
                updateChecker.resetPresentation()
            })
                .environment(updateChecker)
                .preferredColorScheme(.dark)
                .task {
                    #if PEEL_Debug
                    // Existing UI tests use disposable storage and must not contact GitHub.
                    if ProcessInfo.processInfo.environment["PEEL_UI_TEST_STORAGE_DOMAIN"]?.hasPrefix("PeelUITests.") == true { return }
                    #endif
                    await updateChecker.checkAtStartup()
                }
                .sheet(isPresented: $updateChecker.showsUpdate) {
                    if let update = updateChecker.availableUpdate {
                        PeelUpdateSheet(update: update)
                    }
                }
        }
    }
}
