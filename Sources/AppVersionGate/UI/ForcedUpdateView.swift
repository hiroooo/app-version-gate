#if canImport(SwiftUI) && os(iOS)
import SwiftUI

public struct ForcedUpdateView: View {
    let latestVersion: String
    let releaseNotes: String?
    let storeUrl: URL

    @Environment(\.openURL) private var openURL

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.systemBackground), Color(.secondarySystemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundStyle(.orange)

                VStack(spacing: 12) {
                    Text("更新が必要です")
                        .font(.title).bold()
                    Text("このバージョンはサポートを終了しました。\nApp Store から最新版（\(latestVersion)）をダウンロードしてください。")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 24)
                }

                if let releaseNotes, !releaseNotes.isEmpty {
                    ScrollView {
                        Text(releaseNotes)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxHeight: 120)
                    .padding(.horizontal, 32)
                }

                Spacer()

                Button {
                    openURL(storeUrl)
                } label: {
                    Text("App Store を開く")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
            }
            .padding(.top, 80)
        }
        .interactiveDismissDisabled(true)
    }
}
#endif
