import SwiftUI

struct PeelUpdateSheet: View {
    let update: ReleaseUpdateChecker.Update
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var showsPreviewNotice = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Label(update.isPreview ? "Update Preview" : "Update Available",
                          systemImage: "arrow.down.circle.fill")
                        .font(.title2.bold())
                        .foregroundStyle(orange)
                    Text(update.isPreview ? "Demo update" : "Peel \(update.version)")
                        .font(.headline)
                    Text("What’s New")
                        .font(.headline)
                    Text(verbatim: update.changelog)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .accessibilityIdentifier("updateChangelog")
                }
                .padding(22)
            }
            .background(bg.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 10) {
                    Button {
                        if let url = update.downloadURL {
                            openURL(url)
                        } else {
                            showsPreviewNotice = true
                        }
                    } label: {
                        Label("Download", systemImage: "arrow.down")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OrangeButton())
                    .accessibilityIdentifier("downloadUpdate")
                    Text(update.isPreview ? "Preview only, no download." : "Opens GitHub. Install the update using your sideloading app.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(22)
                .background(bg)
            }
            .navigationTitle("Peel Update")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close update")
                }
            }
            .alert("Demo Update", isPresented: $showsPreviewNotice) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("This is a preview. Nothing will be downloaded.")
            }
        }
        .tint(orange)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
