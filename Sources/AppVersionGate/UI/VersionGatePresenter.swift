#if canImport(SwiftUI) && os(iOS)
import SwiftUI

public extension View {
    func versionGate(_ gate: VersionGate) -> some View {
        modifier(VersionGateModifier(gate: gate))
    }
}

private struct VersionGateModifier: ViewModifier {
    let gate: VersionGate

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: recommendedBinding) {
                if case .recommended(let latest, let url, let notes) = gate.decision {
                    RecommendedUpdateSheet(
                        latestVersion: latest.description,
                        releaseNotes: notes,
                        storeUrl: url,
                        onLater: { gate.dismissRecommended() }
                    )
                }
            }
            .fullScreenCover(isPresented: forcedBinding) {
                if case .forced(let latest, let url, let notes) = gate.decision {
                    ForcedUpdateView(
                        latestVersion: latest.description,
                        releaseNotes: notes,
                        storeUrl: url
                    )
                }
            }
    }

    private var recommendedBinding: Binding<Bool> {
        Binding(
            get: { if case .recommended = gate.decision { true } else { false } },
            set: { _ in }
        )
    }

    private var forcedBinding: Binding<Bool> {
        Binding(
            get: { if case .forced = gate.decision { true } else { false } },
            set: { _ in }
        )
    }
}
#endif
