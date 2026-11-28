import SwiftUI

struct UnfollowDetailView: View {
    @EnvironmentObject private var model: PeelModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsDailyLimitAlert = false
    @State private var importRequest: DocumentImportKind?
    @State private var trimTarget: String?
    @State private var search = ""
    @FocusState private var isSearchFocused: Bool
    @State private var filter = AccountListFilter.remaining
    @State private var sort = AccountListSort.original
    var visible: [String] {
        let d = model.doneSet
        let filtered = model.queue.users.filter { user in
            (search.isEmpty || user.localizedCaseInsensitiveContains(search)) &&
            filter.includes(user, reviewed: d, excluded: model.excluded)
        }
        return sort.ordered(filtered)
    }
    var body: some View {
        ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if model.instagramLoginConfirmed && model.queue.mode == "comparison" {
                        unfollowReviewPanel
                    } else {
                        unavailableAccounts
                    }
                }.padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 20)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(bg.ignoresSafeArea())
            .foregroundStyle(.white)
            .navigationTitle("Unfollowers")
            .navigationBarTitleDisplayMode(.inline)
            .documentImporter(request: $importRequest, model: model)
            .sheet(isPresented: Binding(get: { model.instagramUser != nil && model.browserMode == .unfollow }, set: { if !$0 { model.instagramUser = nil } }), onDismiss: {
                if model.showsSafetyLimitWarning {
                    model.showsSafetyLimitWarning = false
                    showsDailyLimitAlert = true
                }
            }) {
                BrowserSheet(model: model)
            }
            .alert("Start from here?", isPresented: Binding(get: { trimTarget != nil }, set: { if !$0 { trimTarget = nil } })) {
                Button("Trim Queue", role: .destructive) { if let user = trimTarget { model.start(at: user) }; trimTarget = nil }
                Button("Cancel", role: .cancel) { trimTarget = nil }
            } message: { Text("This removes every account before @\(trimTarget ?? "") from your queue, including their review marks. You cannot undo it without a saved progress file.") }
        .operationFeedback(model: model, enabled: model.instagramUser == nil, chooseFile: { importRequest = .archive },
                           chooseRestore: { importRequest = .backup })
        .alert("Safety Limits", isPresented: $model.showsSafetyIntroduction) {
            Button("I Understand") { model.acknowledgeSafetyIntroduction() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Safety Limits cap daily profile reviews. Manage them in Menu → Safety Limits. Reviews do not confirm unfollows.")
        }
        .alert("Daily Limit Reached", isPresented: $showsDailyLimitAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your session has ended. Raise your daily limit in Menu → Safety Limits, turn limits off, or come back tomorrow.")
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            while !Task.isCancelled {
                model.safetyLimits.refreshDay()
                do { try await Task.sleep(for: .seconds(60)) }
                catch { return }
            }
        }
        .tint(orange)
    }
    private var unavailableAccounts: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Unfollow").font(.title3.bold())
            Button {} label: {
                Label("Mass Unfollow", systemImage: "person.crop.circle.badge.minus")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(15)
                    .foregroundStyle(.white)
                    .background(Color.gray.opacity(0.28), in: RoundedRectangle(cornerRadius: 14))
            }
            .disabled(true)
            Label(
                model.instagramLoginConfirmed
                    ? LocalizedStringResource("Your accounts will appear here after comparing lists.")
                    : LocalizedStringResource("Please login to instagram first to manage your lists."),
                systemImage: "person.2"
            )
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.vertical, 12)
        }
        .padding(18)
        .background(panel, in: RoundedRectangle(cornerRadius: 22))
        
    }

    private var unfollowReviewPanel: some View {
        let remainingCount = model.remaining
        let canStartReview = model.canEditLists && model.canEvaluateLists &&
            model.queue.mode == "comparison" && remainingCount > 0 && !model.safetyLimits.isBlocked
        return VStack(alignment: .leading, spacing: 16) {
            AnyLayout(accessibilityLayout: dynamicTypeSize.isAccessibilitySize) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Unfollow")
                        .font(.title3.bold())
                    Text("Accounts that don't follow you back")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if !model.queue.users.isEmpty {
                    Text("\(remainingCount) left")
                        .font(.caption.monospacedDigit().weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            AnyLayout(accessibilityLayout: dynamicTypeSize.isAccessibilitySize) {
                Text("\(model.queue.done.count) of \(model.queue.users.count) reviewed")
                Spacer()
                Text("\(remainingCount) remaining")
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
            PeelProgressBar(fraction: model.queue.users.isEmpty ? 0 :
                Double(model.queue.done.count) / Double(model.queue.users.count))
            .accessibilityLabel("Mass Unfollow progress")
            Button { model.requestMassUnfollow() } label: {
                HStack {
                    Image(systemName: "person.crop.circle.badge.minus")
                    Text("Mass Unfollow")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                }
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 17)
                .frame(minHeight: 48)
                .foregroundStyle((!canStartReview) ? Color.white.opacity(0.42) : Color.black)
                .background(
                    (!canStartReview)
                    ? Color.gray.opacity(0.28) : orange,
                    in: RoundedRectangle(cornerRadius: 14)
                )
            }
            .buttonStyle(.plain)
            .disabled(!canStartReview)
            if model.safetyLimits.isBlocked {
                Text("Daily limit reached. Resets tomorrow.").font(.caption).foregroundStyle(.secondary)
            }
            if let user = model.queue.lastOpened {
                Text("Last reviewed  @\(user)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !model.queue.users.isEmpty {
                Rectangle()
                    .fill(.white.opacity(0.10))
                    .frame(height: 1)
                listPanel
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "person.2")
                        .foregroundStyle(.secondary)
                    Text("Your accounts will appear here after comparing lists.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 18)
            }
        }
        .padding(18)
        .background(panel, in: RoundedRectangle(cornerRadius: 22))
    }

    private var listPanel: some View {
        let rows = visible
        let numberColumnCount = model.accountNumberColumnCount
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 9) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search usernames", text: $search)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($isSearchFocused)
                    .accessibilityIdentifier("usernameSearch")
                if isSearchFocused || !search.isEmpty {
                    Button {
                        search = ""
                        isSearchFocused = false
                    } label: {
                        Image(systemName: "xmark")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.gray)
                    .accessibilityLabel("Cancel search")
                    .accessibilityHint("Clears the search and dismisses the keyboard")
                    .accessibilityIdentifier("cancelUsernameSearch")
                }
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
            AnyLayout(accessibilityLayout: dynamicTypeSize.isAccessibilitySize) {
                Picker("Filter", selection: $filter) { ForEach(AccountListFilter.allCases) { Text($0.title).tag($0) } }
                    .accessibilityIdentifier("accountFilter")
                Picker("Sort", selection: $sort) { ForEach(AccountListSort.allCases) { Text($0.title).tag($0) } }
            }.font(.caption)
            Text("\(rows.count) accounts shown", comment: "Number of accounts matching the current search and filter.").font(.caption).foregroundStyle(.secondary)
            LazyVStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.element) { index, user in
                        AccountReviewRow(
                            username: user, index: index + 1, numberColumnCount: numberColumnCount,
                            status: model.excluded.contains(user) ? "Excluded" : model.doneSet.contains(user) ? "Reviewed" : "Awaiting review",
                            actionTitle: "Unfollow", enabled: model.canEvaluateLists && !model.safetyLimits.isBlocked, allowsAvatarNetwork: true,
                            excluded: model.excluded.contains(user),
                            open: { model.openInBrowser(user) },
                            toggleExclusion: { model.toggleExclude(user) },
                            trim: { trimTarget = user }
                        )
                        .disabled(!model.canEditLists)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(.white.opacity(0.065)).frame(height: 1)
                        }
                    }
                }
        }
    }
}
