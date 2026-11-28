import SwiftUI

struct PeelSafetyLimitsView: View {
    let limits: SafetyLimitsStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsTurnOffWarning = false

    var body: some View {
        Form {
            Section {
                Toggle(isOn: Binding(
                    get: { limits.isEnabled },
                    set: { enabled in
                        if enabled { limits.setEnabled(true) }
                        else { showsTurnOffWarning = true }
                    }
                )) {
                    Label(limits.isEnabled ? LocalizedStringResource("Safety Limits are on") :
                            LocalizedStringResource("Safety Limits are off"),
                          systemImage: limits.isEnabled ? "shield.lefthalf.filled" : "shield.slash")
                }
                .accessibilityIdentifier("safetyLimitsToggle")
            }
            Section {
                LabeledContent("Daily review limit") {
                    Text(limits.dailyLimit, format: .number).monospacedDigit()
                }
                Slider(value: Binding(
                    get: { Double(limits.dailyLimit) },
                    set: { limits.setDailyLimit(Int($0.rounded())) }
                ), in: 25...100) {
                    Text("Daily review limit")
                } minimumValueLabel: {
                    Text(25, format: .number)
                } maximumValueLabel: {
                    Text(100, format: .number)
                }
                .accessibilityValue(Text("\(limits.dailyLimit) profiles per day"))
                .accessibilityIdentifier("safetyLimitSlider")
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: limits.setDailyLimit(min(100, limits.dailyLimit + 1))
                    case .decrement: limits.setDailyLimit(max(25, limits.dailyLimit - 1))
                    @unknown default: break
                    }
                }
                .disabled(!limits.isEnabled)
                LabeledContent("Profiles reviewed today") {
                    Text(limits.reviewedCount, format: .number).monospacedDigit()
                }
            } footer: {
                Text("Counts unique profile reviews, not confirmed unfollows. Resets at midnight.")
            }
            Section {
                Button { limits.setDailyLimit(25) } label: {
                    LabeledContent("New Accounts") { Text(25, format: .number).monospacedDigit() }
                }
                .accessibilityLabel("New Accounts, 25 profiles per day")
                .accessibilityIdentifier("newAccountSafetyPreset")
                Button { limits.setDailyLimit(100) } label: {
                    LabeledContent("Established Accounts") { Text(100, format: .number).monospacedDigit() }
                }
                .accessibilityLabel("Established Accounts, 100 profiles per day")
                .accessibilityIdentifier("establishedAccountSafetyPreset")
            } header: {
                Text("Recommended Configuration")
            } footer: {
                Text("New: under 12 months. Established: 12 months or older. Peel presets, no limit guarantees account safety.")
            }
            .disabled(!limits.isEnabled)
            Section {
                NavigationLink {
                    PeelSafetyGuidelinesView()
                } label: {
                    Label("Safety Guidelines", systemImage: "shield.checkered")
                }
                .accessibilityIdentifier("safetyGuidelinesLink")
            }
        }
        .scrollContentBackground(.hidden)
        .background(bg.ignoresSafeArea())
        .tint(orange)
        .navigationTitle("Safety Limits")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Turn Off Safety Limits?", isPresented: $showsTurnOffWarning) {
            Button("Turn Off Safety Limits", role: .destructive) { limits.setEnabled(false) }
            Button("Keep Safety Limits On", role: .cancel) { }
        } message: {
            Text("This removes Peel’s daily block. Frequent activity may lead to Instagram restrictions or suspension.")
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            while !Task.isCancelled {
                limits.refreshDay()
                do { try await Task.sleep(for: .seconds(60)) }
                catch { return }
            }
        }
    }
}
