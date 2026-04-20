import Foundation

public enum UpdateDecision: Sendable, Equatable {
    case none
    case recommended(latest: SemanticVersion, storeUrl: URL, releaseNotes: String?)
    case forced(latest: SemanticVersion, storeUrl: URL, releaseNotes: String?)

    public static func evaluate(
        current: SemanticVersion,
        config: VersionGateConfig,
        locale: Locale = .current
    ) -> UpdateDecision {
        let majorKey = String(current.major)
        guard let entry = config.majors[majorKey] else { return .none }
        guard
            let latest = SemanticVersion(entry.latestVersion),
            let minSupported = SemanticVersion(entry.minSupportedVersion),
            let storeUrl = URL(string: config.storeUrl)
        else { return .none }

        let notes = config.releaseNote(for: locale)

        if current < minSupported {
            return .forced(latest: latest, storeUrl: storeUrl, releaseNotes: notes)
        }
        if current < latest {
            return .recommended(latest: latest, storeUrl: storeUrl, releaseNotes: notes)
        }
        return .none
    }
}
