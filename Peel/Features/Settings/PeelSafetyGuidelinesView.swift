import SwiftUI

struct PeelSafetyGuidelinesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Protect Your Instagram Account")
                        .font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("Instagram uses automated systems to detect spam, suspicious behaviour and excessive account activity. Following these guidelines may help reduce the risk of temporary restrictions.")
                }
                guidelines("Avoid excessive activity") {
                    Text("Avoid unfollowing large numbers of accounts in a short period.")
                    Text("Avoid prolonged, uninterrupted unfollowing sessions.")
                    Text("Avoid excessive following, unfollowing, liking or commenting within the same period.")
                    Text("Do not treat your daily allowance as a target that must be reached.")
                }
                guidelines("Be cautious with newer accounts") {
                    Text("Newly created accounts may be more susceptible to activity restrictions.")
                    Text("Avoid aggressive account cleanup shortly after creating an Instagram account.")
                    Text("Use conservative safety limits if your account has been inactive for an extended period.")
                    Text("Account age alone does not guarantee higher activity allowances.")
                }
                guidelines("Avoid automation and unauthorised services") {
                    Text("Do not use automated following or unfollowing tools.")
                    Text("Avoid bots, scripts and services that perform Instagram actions on your behalf.")
                    Text("Do not provide your Instagram credentials to untrusted third-party services.")
                    Text("Avoid services offering artificial followers, likes or engagement.")
                }
                guidelines("Respect Instagram restrictions") {
                    Text("Stop unfollowing immediately if Instagram displays an activity restriction, spam warning or security challenge.")
                    Text("Do not repeatedly attempt an action that Instagram has blocked.")
                    Text("Do not attempt to bypass restrictions using VPNs, proxies, alternative devices or other applications.")
                    Text("Resume activity only after Instagram has lifted the restriction.")
                }
                guidelines("Account for activity outside Peel") {
                    Text("Peel cannot monitor actions performed directly through Instagram or other applications. Consider your overall Instagram activity before continuing a review session.")
                }
                guidelines("Understand Peel's Safety Limits") {
                    Text("Peel counts unique profile reviews, not confirmed unfollows. Its safety limits are intended to encourage responsible account management.")
                    Text("Instagram does not publicly disclose its exact unfollow thresholds. Peel's recommended configurations are independent presets and are not official Meta limits.")
                    Text("No configuration guarantees protection against account restrictions, regardless of account age.")
                }
                guidelines("Official Instagram Resources") {
                    if let url = URL(string: "https://help.instagram.com/477434105621119/") {
                        Link("Instagram Community Standards", destination: url)
                    }
                    if let url = URL(string: "https://help.instagram.com/581066165581870/") {
                        Link("Instagram Terms of Use", destination: url)
                    }
                    if let url = URL(string: "https://help.instagram.com/338481628002750/") {
                        Link("Instagram Account Status", destination: url)
                    }
                }
            }
            .font(.body)
            .fixedSize(horizontal: false, vertical: true)
            .padding(20)
            .frame(maxWidth: 680, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(bg.ignoresSafeArea())
        .tint(orange)
        .navigationTitle("Safety Guidelines")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func guidelines<Content: View>(
        _ title: LocalizedStringResource,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline).accessibilityAddTraits(.isHeader)
            content()
        }
    }
}
