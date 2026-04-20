import Foundation
import Observation

public protocol VersionGateNetworking: Sendable {
    func data(from url: URL) async throws -> (Data, URLResponse)
}

extension URLSession: VersionGateNetworking {}

public protocol VersionGateStorage: Sendable {
    func date(forKey key: String) -> Date?
    func setDate(_ date: Date?, forKey key: String)
}

private final class UserDefaultsStorage: VersionGateStorage, @unchecked Sendable {
    let defaults: UserDefaults

    init(defaults: UserDefaults) { self.defaults = defaults }

    func date(forKey key: String) -> Date? {
        let value = defaults.double(forKey: key)
        return value > 0 ? Date(timeIntervalSince1970: value) : nil
    }

    func setDate(_ date: Date?, forKey key: String) {
        if let date {
            defaults.set(date.timeIntervalSince1970, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }
}

@MainActor
@Observable
public final class VersionGate {
    public private(set) var decision: UpdateDecision = .none

    private let bundleId: String
    private let currentVersion: SemanticVersion
    private let configBaseURL: URL
    private let locale: Locale
    private let networking: any VersionGateNetworking
    private let storage: any VersionGateStorage
    private let dismissWindow: TimeInterval
    private let now: @Sendable () -> Date

    public convenience init(
        bundleId: String,
        currentVersion: String,
        configBaseURL: URL,
        locale: Locale = .current
    ) {
        self.init(
            bundleId: bundleId,
            currentVersion: currentVersion,
            configBaseURL: configBaseURL,
            locale: locale,
            networking: URLSession.shared,
            storage: UserDefaultsStorage(defaults: .standard),
            dismissWindow: 24 * 60 * 60,
            now: { Date() }
        )
    }

    public init(
        bundleId: String,
        currentVersion: String,
        configBaseURL: URL,
        locale: Locale,
        networking: any VersionGateNetworking,
        storage: any VersionGateStorage,
        dismissWindow: TimeInterval,
        now: @escaping @Sendable () -> Date
    ) {
        self.bundleId = bundleId
        self.currentVersion = SemanticVersion(currentVersion) ?? SemanticVersion(major: 0, minor: 0, patch: 0)
        self.configBaseURL = configBaseURL
        self.locale = locale
        self.networking = networking
        self.storage = storage
        self.dismissWindow = dismissWindow
        self.now = now
    }

    public func check() async {
        let url = configBaseURL.appendingPathComponent("\(bundleId).json")
        do {
            let (data, _) = try await networking.data(from: url)
            let config = try JSONDecoder().decode(VersionGateConfig.self, from: data)
            let next = UpdateDecision.evaluate(current: currentVersion, config: config, locale: locale)
            decision = applyDismissSuppression(to: next)
        } catch {
            decision = .none
        }
    }

    public func dismissRecommended() {
        guard case .recommended(let latest, _, _) = decision else { return }
        storage.setDate(now(), forKey: dismissKey(for: latest))
        decision = .none
    }

    private func applyDismissSuppression(to decision: UpdateDecision) -> UpdateDecision {
        guard case .recommended(let latest, _, _) = decision else { return decision }
        guard let dismissedAt = storage.date(forKey: dismissKey(for: latest)) else { return decision }
        if now().timeIntervalSince(dismissedAt) < dismissWindow {
            return .none
        }
        return decision
    }

    private func dismissKey(for latest: SemanticVersion) -> String {
        "AppVersionGate.dismissedAt.\(bundleId).\(latest)"
    }
}
