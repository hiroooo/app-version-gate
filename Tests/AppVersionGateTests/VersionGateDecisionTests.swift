import Foundation
import Testing
@testable import AppVersionGate

@Suite("UpdateDecision")
struct VersionGateDecisionTests {
    private func config(majors: [String: (latest: String, min: String)]) -> VersionGateConfig {
        let dict: [String: [String: String]] = majors.reduce(into: [:]) { acc, entry in
            acc[entry.key] = [
                "latestVersion": entry.value.latest,
                "minSupportedVersion": entry.value.min,
            ]
        }
        let body: [String: Any] = [
            "storeUrl": "https://apps.apple.com/jp/app/id000",
            "majors": dict,
        ]
        let data = try! JSONSerialization.data(withJSONObject: body)
        return try! JSONDecoder().decode(VersionGateConfig.self, from: data)
    }

    @Test("v1.4 × min 1.5 → forced (v1 系内で強制)")
    func v1UnderMinIsForced() {
        let decision = UpdateDecision.evaluate(
            current: SemanticVersion("1.4.0")!,
            config: config(majors: ["1": (latest: "1.9.0", min: "1.5.0")])
        )
        if case .forced(let latest, _, _) = decision {
            #expect(latest == SemanticVersion("1.9.0"))
        } else {
            Issue.record("Expected .forced, got \(decision)")
        }
    }

    @Test("v1.6 × latest 1.9 min 1.5 → recommended")
    func v1UnderLatestIsRecommended() {
        let decision = UpdateDecision.evaluate(
            current: SemanticVersion("1.6.0")!,
            config: config(majors: ["1": (latest: "1.9.0", min: "1.5.0")])
        )
        if case .recommended = decision {} else {
            Issue.record("Expected .recommended, got \(decision)")
        }
    }

    @Test("v1.6 × majors に 2 のみ定義 → none（メジャー跨ぎでは何もしない）")
    func v1WithoutMajorEntryIsNone() {
        let decision = UpdateDecision.evaluate(
            current: SemanticVersion("1.6.0")!,
            config: config(majors: ["2": (latest: "2.3.0", min: "2.3.0")])
        )
        #expect(decision == .none)
    }

    @Test("v2.0 × min 2.2 → forced（v2 系内で強制）")
    func v2UnderMinIsForced() {
        let decision = UpdateDecision.evaluate(
            current: SemanticVersion("2.0.0")!,
            config: config(majors: ["2": (latest: "2.3.0", min: "2.2.0")])
        )
        if case .forced = decision {} else {
            Issue.record("Expected .forced, got \(decision)")
        }
    }

    @Test("未知メジャー v3 × majors に 1,2 のみ → none")
    func unknownMajorIsNone() {
        let decision = UpdateDecision.evaluate(
            current: SemanticVersion("3.0.0")!,
            config: config(majors: [
                "1": (latest: "1.9.0", min: "1.5.0"),
                "2": (latest: "2.3.0", min: "2.2.0"),
            ])
        )
        #expect(decision == .none)
    }

    @Test("current == latest → none")
    func equalsLatestIsNone() {
        let decision = UpdateDecision.evaluate(
            current: SemanticVersion("1.9.0")!,
            config: config(majors: ["1": (latest: "1.9.0", min: "1.5.0")])
        )
        #expect(decision == .none)
    }

    @Test("買い切り保護: v1 課金済ユーザーに v2 を強制しない")
    func purchasedV1UserIsNotForcedToV2() {
        let decision = UpdateDecision.evaluate(
            current: SemanticVersion("1.9.0")!,
            config: config(majors: [
                "1": (latest: "1.9.0", min: "1.0.0"),
                "2": (latest: "2.0.0", min: "2.0.0"),
            ])
        )
        #expect(decision == .none)
    }
}
