import Foundation

public struct VersionGateConfig: Sendable, Decodable {
    public struct MajorEntry: Sendable, Decodable {
        public let latestVersion: String
        public let minSupportedVersion: String
    }

    public let storeUrl: String
    public let releaseNotes: [String: String]?
    public let updatedAt: String?
    public let majors: [String: MajorEntry]

    public func releaseNote(for locale: Locale) -> String? {
        guard let releaseNotes else { return nil }
        let code = locale.language.languageCode?.identifier ?? "en"
        return releaseNotes[code] ?? releaseNotes["en"] ?? releaseNotes.values.first
    }
}
