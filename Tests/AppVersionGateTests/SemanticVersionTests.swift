import Testing
@testable import AppVersionGate

@Suite("SemanticVersion")
struct SemanticVersionTests {
    @Test func parsesThreeComponent() {
        let v = SemanticVersion("1.2.3")
        #expect(v?.major == 1 && v?.minor == 2 && v?.patch == 3)
    }

    @Test func parsesTwoComponent() {
        let v = SemanticVersion("1.2")
        #expect(v?.major == 1 && v?.minor == 2 && v?.patch == 0)
    }

    @Test func parsesSingleComponent() {
        let v = SemanticVersion("1")
        #expect(v?.major == 1 && v?.minor == 0 && v?.patch == 0)
    }

    @Test func rejectsEmpty() {
        #expect(SemanticVersion("") == nil)
    }

    @Test func rejectsNonNumeric() {
        #expect(SemanticVersion("1.x.3") == nil)
        #expect(SemanticVersion("a.b.c") == nil)
    }

    @Test func rejectsNegative() {
        #expect(SemanticVersion("-1.0.0") == nil)
    }

    @Test(arguments: [
        ("1.0.0", "1.0.1", true),
        ("1.0.1", "1.1.0", true),
        ("1.1.0", "2.0.0", true),
        ("1.0.0", "1.0.0", false),
        ("2.0.0", "1.9.9", false),
    ])
    func comparesCorrectly(lhs: String, rhs: String, lessThan: Bool) {
        let left = SemanticVersion(lhs)!
        let right = SemanticVersion(rhs)!
        #expect((left < right) == lessThan)
    }

    @Test func describesAsString() {
        #expect(SemanticVersion("1.2.3")!.description == "1.2.3")
    }
}
