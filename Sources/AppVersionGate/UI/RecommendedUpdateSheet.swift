#if canImport(SwiftUI) && os(iOS)
import SwiftUI

public struct RecommendedUpdateSheet: View {
    let latestVersion: String
    let releaseNotes: String?
    let storeUrl: URL
    let onLater: () -> Void

    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "sparkles")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(.tint)
                .padding(.top, 32)

            VStack(spacing: 8) {
                Text("新しいバージョンがあります")
                    .font(.title2).bold()
                Text("バージョン \(latestVersion)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if let releaseNotes, !releaseNotes.isEmpty {
                ScrollView {
                    Text(releaseNotes)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 160)
                .padding(.horizontal, 24)
            }

            Spacer()

            VStack(spacing: 12) {
                Button {
                    openURL(storeUrl)
                    dismiss()
                } label: {
                    Text("App Store で更新")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)

                Button {
                    onLater()
                    dismiss()
                } label: {
                    Text("後で")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .presentationDetents([.medium, .large])
    }
}
#endif
