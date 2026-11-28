import SwiftUI

struct PeelMenuView: View {
    @Environment(ReleaseUpdateChecker.self) private var updateChecker
    @Environment(\.openURL) private var openURL
    var onHardReset: () async throws -> Void = {}
    @State private var showHardReset = false
    @State private var isResetting = false
    @State private var hardResetFailed = false
    @State private var updateResult: ReleaseUpdateChecker.Result?
    @EnvironmentObject private var model: PeelModel
    @State private var debugUnlocked = false
    @State private var showsDebugActivation = false
    private enum MenuRoute: Hashable { case debug }
    @State private var navigationPath: [MenuRoute] = []
    @State private var showsSampleReplacement = false
    @State private var showsUpdatePreview = false
    @State private var versionTapCount = 0
    @State private var importRequest: DocumentImportKind?
    @State private var guideImportRequest: DocumentImportKind?
    @State private var shareFile: URL?
    @State private var showClear = false
    @State private var showExportGuide = false
    @State private var showLogoutConfirmation = false
    @State private var loggingOut = false
    @State private var showingLogin = false
    @ObservedObject private var avatarStore = InstagramAvatarStore.shared
    @State private var showClearCache = false
    @State private var showCacheError = false
    @State private var cacheSizeAvailable = false
    var body: some View {
        NavigationStack(path: $navigationPath) {
            Form {
                Section("Your Data") {
                    NavigationLink { backupView } label: {
                        Label("Backup", systemImage: "externaldrive")
                    }
                    .accessibilityIdentifier("backupMenu")
                    NavigationLink { resetDataView } label: {
                        Label("Reset Data", systemImage: "arrow.counterclockwise")
                    }
                }
                Section("Information") {
                    NavigationLink { HowPeelWorksView() } label: {
                        Label("How Peel Works", systemImage: "info.circle")
                    }
                    NavigationLink { PeelPrivacyView() } label: {
                        Label("Privacy & Storage", systemImage: "lock.shield")
                    }
                    NavigationLink { PeelSafetyLimitsView(limits: model.safetyLimits) } label: {
                        Label("Safety Limits", systemImage: "shield.lefthalf.filled")
                    }
                    .accessibilityIdentifier("safetyLimitsMenu")
                    NavigationLink { PeelLicenseView() } label: {
                        Label("License", systemImage: "doc.text")
                    }
                }
                Section("About Peel") {
                    NavigationLink { authorView } label: {
                        Label("By Ian Gnk", systemImage: "heart.fill")
                    }
                    Button {
                        Task { updateResult = await updateChecker.checkManually() }
                    } label: {
                        Label(updateChecker.isChecking ? LocalizedStringResource("Checking for Updates…") : LocalizedStringResource("Check for Updates"),
                              systemImage: "arrow.triangle.2.circlepath")
                    }
                    .disabled(updateChecker.isChecking)
                    .accessibilityIdentifier("checkForUpdates")
                    if let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String {
                        Button {
                            guard !debugUnlocked else { return }
                            versionTapCount += 1
                            if versionTapCount == 5 {
                                versionTapCount = 0
                                showsDebugActivation = true
                            }
                        } label: {
                            LabeledContent {
                                Text(verbatim: version)
                            } label: {
                                Label("Version", systemImage: "info.circle")
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(Text("Tap five times to reveal Debug"))
                        .accessibilityValue(debugUnlocked ? Text("Debug unlocked") : Text("Debug locked"))
                        .accessibilityIdentifier("debugVersion")
                    }
                    if debugUnlocked {
                        NavigationLink(value: MenuRoute.debug) {
                            Label("Debug", systemImage: "ladybug")
                        }
                        .accessibilityIdentifier("debugMenu")
                    }
                }
            }
            .scrollContentBackground(.hidden).background(bg.ignoresSafeArea())
            
            .alert("Debug mode activated", isPresented: $showsDebugActivation) {
                Button("OK") { debugUnlocked = true }
            }
            .navigationDestination(for: MenuRoute.self) { _ in debugView }
            .navigationTitle("Menu")
            .navigationBarTitleDisplayMode(.inline)
            .alert(updateAlertTitle, isPresented: Binding(
                get: { updateResult != nil },
                set: { if !$0 { updateResult = nil } }
            ), presenting: updateResult) { result in
                if case .available(let update) = result {
                    Button("View Release") { openURL(update.url) }
                    Button("Not Now", role: .cancel) { }
                } else {
                    Button("OK", role: .cancel) { }
                }
            } message: { result in
                switch result {
                case .available(let update):
                    Text("Peel \(update.version) is available. Open GitHub to view the release. Updates are installed manually.")
                case .current(let installed, let latest):
                    Text("Installed version: \(installed). Latest release: \(latest).",
                         comment: "The first variable is the installed app version; the second is the latest published release version.")
                case .unavailable:
                    Text("Please try again later.")
                }
            }
            .sheet(isPresented: $showExportGuide) {
                NavigationStack {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            Label("Your Peel backup", systemImage: "square.and.arrow.up.circle.fill")
                                .font(.title2.bold())
                                .foregroundStyle(orange)
                            Text("This exports a JSON file containing:")
                                .font(.headline)
                            Label("Imported Following and Followers lists", systemImage: "person.2")
                            Label("Your review progress and queue", systemImage: "checkmark.circle")
                            Label("Excluded accounts", systemImage: "hand.raised")
                            Text("It does not export Instagram passwords, photos, or login information. Keep the file private because it contains usernames.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button {
                                if let url = model.exportFile() {
                                    showExportGuide = false
                                    shareFile = url
                                }
                            } label: {
                                Label("Export JSON Backup", systemImage: "square.and.arrow.up")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(OrangeButton())
                        }
                        .padding(22)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                    }
                    .background(bg.ignoresSafeArea())
                    .navigationTitle("Save Progress")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") { showExportGuide = false }
                        }
                    }
                }
                .documentImporter(request: $guideImportRequest, model: model)
                .operationFeedback(model: model, chooseRestore: { guideImportRequest = .backup }, retryExport: {
                    if let url = model.exportFile() { showExportGuide = false; shareFile = url }
                })
                .presentationDetents([.medium, .large])
            }
            .documentImporter(request: $importRequest, model: model)


        }
        .operationFeedback(model: model, enabled: !showExportGuide, chooseRestore: { importRequest = .backup })
        .tint(.primary)
    }

    private var updateAlertTitle: LocalizedStringResource {
        switch updateResult {
        case .available: return "Update Available"
        case .current(let installed, let latest):
            return installed == latest ? "You’re Up to Date" : "No Update Available"
        case .unavailable: return "Could Not Check for Updates"
        case nil: return "Check for Updates"
        }
    }

    private var authorView: some View {
        Form {
            if let githubURL = URL(string: "https://github.com/gnkian/") {
                Link(destination: githubURL) {
                    Label {
                        Text("GitHub")
                    } icon: {
                        Image("GitHubIcon").resizable().scaledToFit().frame(width: 20, height: 20)
                    }
                }
            }
            if let linkedInURL = URL(string: "https://www.linkedin.com/in/ioannisgnk") {
                Link(destination: linkedInURL) {
                    Label {
                        Text("LinkedIn")
                    } icon: {
                        Image("LinkedInIcon").resizable().scaledToFit().frame(width: 20, height: 20)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(bg.ignoresSafeArea())
        .navigationTitle("By Ian Gnk")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var backupView: some View {
        Form {
            Button { showExportGuide = true } label: {
                Label("Save Progress", systemImage: "square.and.arrow.up")
            }
            Button { importRequest = .backup } label: {
                Label("Restore Progress", systemImage: "square.and.arrow.down")
            }
        }
        .scrollContentBackground(.hidden)
        .background(bg.ignoresSafeArea())
        .navigationTitle("Backup")
        .navigationBarTitleDisplayMode(.inline)
        .background {
            if let file = shareFile {
                ActivitySheet(items: [file], beginActivity: { model.beginExportSharing(file) }, onDismiss: {
                    if shareFile == file { shareFile = nil }
                })
                .id(file)
            }
        }
    }

    private var debugView: some View {
        Form {
            Button {
                showsSampleReplacement = true
            } label: {
                Label("Load Sample Lists", systemImage: "doc.zipper")
            }
            .disabled(!model.canSaveSampleLists)
            .accessibilityIdentifier("loadDemoAccounts")
            Button { showsUpdatePreview = true } label: {
                Label("Preview Fake Update", systemImage: "arrow.down.circle")
            }
            .accessibilityIdentifier("fakeUpdate")
            Button(role: .destructive) { showHardReset = true } label: {
                Label(isResetting ? "Resetting…" : "Hard Reset", systemImage: "trash")
            }
            .accessibilityIdentifier("hardReset")
            Button {
                navigationPath.removeAll()
                debugUnlocked = false
                versionTapCount = 0
            } label: {
                Label("Exit Debug Mode", systemImage: "rectangle.portrait.and.arrow.right")
            }
            .accessibilityIdentifier("exitDebugMode")
        }
        .disabled(isResetting)
        .scrollContentBackground(.hidden)
        .background(bg.ignoresSafeArea())
        .sheet(isPresented: $showsUpdatePreview) {
            PeelUpdateSheet(update: ReleaseUpdateChecker.preview)
        }
        .alert("Replace Saved Lists?", isPresented: $showsSampleReplacement) {
            Button("I Have Backed Up", role: .destructive) { model.importSampleArchive(replacingExisting: true) }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Loading sample lists replaces your current lists and exclusions and resets your review progress. Have you backed up your progress? Export a backup from Menu → Backup before continuing. Your Instagram login, Safety Limits settings and daily usage remain unchanged.")
        }
        .navigationTitle("Debug")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Hard Reset Peel?", isPresented: $showHardReset) {
            Button("Hard Reset", role: .destructive) {
                guard !isResetting else { return }
                isResetting = true
                Task {
                    do {
                        try await onHardReset()
                        showsUpdatePreview = false
                        navigationPath.removeAll()
                        debugUnlocked = false
                        versionTapCount = 0
                        isResetting = false
                    } catch {
                        isResetting = false
                        hardResetFailed = true
                    }
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Deletes saved lists, progress, login, cached photos and settings and restores first-launch prompts. Export a backup from Menu → Backup before continuing.")
        }
        .alert("Could Not Complete Reset", isPresented: $hardResetFailed) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please try again.")
        }
    }

    private var resetDataView: some View {
        Form {
            Button(role: .destructive) { showClear = true } label: {
                Label("Reset Lists", systemImage: "trash")
            }

            Button(role: .destructive) { showClearCache = true } label: {
                HStack {
                    Label(avatarStore.isClearingCache ? LocalizedStringResource("Clearing Cache…") : LocalizedStringResource("Clear Cache"), systemImage: "photo")
                    Spacer()
                    if cacheSizeAvailable {
                        Text(avatarStore.cacheBytes, format: .byteCount(style: .file))
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Calculating…").foregroundStyle(.secondary)
                    }
                }
            }
            .disabled(avatarStore.isClearingCache)
            .accessibilityIdentifier("clearPhotoCache")
            Button(role: model.instagramLoginConfirmed ? .destructive : nil) {
                if model.instagramLoginConfirmed { showLogoutConfirmation = true }
                else { showingLogin = true }
            } label: {
                Label(
                    loggingOut ? LocalizedStringResource("Signing out…") :
                        model.instagramLoginConfirmed ? LocalizedStringResource("Log Out of Instagram") : LocalizedStringResource("Login to Instagram"),
                    systemImage: "rectangle.portrait.and.arrow.right"
                )
            }
            .disabled(loggingOut)
            .accessibilityIdentifier("instagramSessionAction")
        }
        .scrollContentBackground(.hidden)
        .background(bg.ignoresSafeArea())
        .navigationTitle("Reset Data")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingLogin) {
            InstagramLoginGuide().environmentObject(model)
        }
        .alert("Clear profile photo cache?", isPresented: $showClearCache) {
            Button("Clear Cache", role: .destructive) {
                Task {
                    do {
                        try await avatarStore.clearCache()
                        cacheSizeAvailable = true
                    } catch { showCacheError = true }
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Clearing the cache will require Peel to reindex the profile photo library.")
        }
        .alert("Could Not Update Photo Cache", isPresented: $showCacheError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please try again. Your imported lists, exclusions, and review progress have not changed.")
        }
        .task {
            do {
                try await avatarStore.refreshCacheSize()
                cacheSizeAvailable = true
            } catch { showCacheError = true }
        }
        .alert("Log out of Instagram?", isPresented: $showLogoutConfirmation) {
            Button("Log Out", role: .destructive) {
                guard model.instagramLoginConfirmed else { return }
                loggingOut = true
                Task {
                    await model.signOut()
                    loggingOut = false
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Clears Instagram and related Meta website sessions in Peel. Imported lists and review progress remain saved.")
        }
        .alert("Reset imported lists?", isPresented: $showClear) {
            Button("Reset Lists", role: .destructive) { model.resetLists() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Deletes imported lists, exclusions, and review progress. Your Instagram login stays connected.")
        }
    }
}
