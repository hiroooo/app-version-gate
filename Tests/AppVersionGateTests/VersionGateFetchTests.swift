import Foundation
import Testing
@testable import AppVersionGate

private final class StubNetworking: VersionGateNetworking, @unchecked Sendable {
    let result: Result<Data, Error>

    init(result: Result<Data, Error>) {
        self.result = result
    }

    func data(from url: URL) async throws -> (Data, URLResponse) {
        switch result {
        case .success(let data):
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (data, response)
        case .failure(let error):
            throw error
        }
    }
}

private final class MemoryStorage: VersionGateStorage, @unchecked Sendable {
    private var dates: [String: Date] = [:]

    func date(forKey key: String) -> Date? { dates[key] }
    func setDate(_ date: Date?, forKey key: String) {
        if let date { dates[key] = date } else { dates.removeValue(forKey: key) }
    }
}

private let validJSON = """
{
  "storeUrl": "https://apps.apple.com/jp/app/id000",
  "majors": {
    "1": { "latestVersion": "1.2.0", "minSupportedVersion": "1.0.0" }
  }
}
""".data(using: .utf8)!

@Suite("VersionGate fetch")
struct VersionGateFetchTests {
    @MainActor
    @Test func recommendedOnFetchSuccess() async {
        let gate = VersionGate(
            bundleId: "jp.example.app",
            currentVersion: "1.1.0",
            configBaseURL: URL(string: "https://example.com")!,
            locale: .init(identifier: "ja_JP"),
            networking: StubNetworking(result: .success(validJSON)),
            storage: MemoryStorage(),
            dismissWindow: 86400,
            now: { Date(timeIntervalSince1970: 1_000_000) }
        )
        await gate.check()
        if case .recommended = gate.decision {} else {
            Issue.record("Expected .recommended, got \(gate.decision)")
        }
    }

    @MainActor
    @Test func noneOnNetworkFailure() async {
        struct DummyError: Error {}
        let gate = VersionGate(
            bundleId: "jp.example.app",
            currentVersion: "1.1.0",
            configBaseURL: URL(string: "https://example.com")!,
            locale: .init(identifier: "ja_JP"),
            networking: StubNetworking(result: .failure(DummyError())),
            storage: MemoryStorage(),
            dismissWindow: 86400,
            now: { Date(timeIntervalSince1970: 1_000_000) }
        )
        await gate.check()
        #expect(gate.decision == .none)
    }

    @MainActor
    @Test func noneOnInvalidJSON() async {
        let gate = VersionGate(
            bundleId: "jp.example.app",
            currentVersion: "1.1.0",
            configBaseURL: URL(string: "https://example.com")!,
            locale: .init(identifier: "ja_JP"),
            networking: StubNetworking(result: .success(Data("not json".utf8))),
            storage: MemoryStorage(),
            dismissWindow: 86400,
            now: { Date(timeIntervalSince1970: 1_000_000) }
        )
        await gate.check()
        #expect(gate.decision == .none)
    }

    @MainActor
    @Test func dismissSuppressesRecommendedWithin24h() async {
        let storage = MemoryStorage()
        let fixedNow = Date(timeIntervalSince1970: 1_000_000)
        let gate = VersionGate(
            bundleId: "jp.example.app",
            currentVersion: "1.1.0",
            configBaseURL: URL(string: "https://example.com")!,
            locale: .init(identifier: "ja_JP"),
            networking: StubNetworking(result: .success(validJSON)),
            storage: storage,
            dismissWindow: 86400,
            now: { fixedNow }
        )
        await gate.check()
        gate.dismissRecommended()

        // 同じ latestVersion で 24h 以内は再表示されない
        let gate2 = VersionGate(
            bundleId: "jp.example.app",
            currentVersion: "1.1.0",
            configBaseURL: URL(string: "https://example.com")!,
            locale: .init(identifier: "ja_JP"),
            networking: StubNetworking(result: .success(validJSON)),
            storage: storage,
            dismissWindow: 86400,
            now: { fixedNow.addingTimeInterval(3600) }
        )
        await gate2.check()
        #expect(gate2.decision == .none)
    }

    @MainActor
    @Test func dismissExpiresAfter24h() async {
        let storage = MemoryStorage()
        let fixedNow = Date(timeIntervalSince1970: 1_000_000)
        let gate = VersionGate(
            bundleId: "jp.example.app",
            currentVersion: "1.1.0",
            configBaseURL: URL(string: "https://example.com")!,
            locale: .init(identifier: "ja_JP"),
            networking: StubNetworking(result: .success(validJSON)),
            storage: storage,
            dismissWindow: 86400,
            now: { fixedNow }
        )
        await gate.check()
        gate.dismissRecommended()

        let gate2 = VersionGate(
            bundleId: "jp.example.app",
            currentVersion: "1.1.0",
            configBaseURL: URL(string: "https://example.com")!,
            locale: .init(identifier: "ja_JP"),
            networking: StubNetworking(result: .success(validJSON)),
            storage: storage,
            dismissWindow: 86400,
            now: { fixedNow.addingTimeInterval(86400 + 1) }
        )
        await gate2.check()
        if case .recommended = gate2.decision {} else {
            Issue.record("Expected .recommended after 24h, got \(gate2.decision)")
        }
    }
}
