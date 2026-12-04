import SwiftUI

#if DEBUG
private struct DebugMenuModifier: ViewModifier {
    let onResetPurchase: () -> Void

    @ObservedObject private var settings = DebugSettings.shared
    @State private var isPresented = false

    func body(content: Content) -> some View {
        content
            .onShake { isPresented = true }
            .confirmationDialog(
                "Debug menu",
                isPresented: $isPresented,
                titleVisibility: .visible
            ) {
                ForEach(PurchaseScenario.allCases) { scenario in
                    Button(scenario == settings.scenario ? "✓ \(scenario.title)" : scenario.title) {
                        settings.scenario = scenario
                        print("[Debug] Scenario set to \(scenario.title)")
                    }
                }
                Button("Reset purchase state", role: .destructive, action: onResetPurchase)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Result of the next purchase / restore. Current: \(settings.scenario.title)")
            }
    }
}
#endif

extension View {
    @ViewBuilder
    func debugMenu(onResetPurchase: @escaping () -> Void) -> some View {
        #if DEBUG
        modifier(DebugMenuModifier(onResetPurchase: onResetPurchase))
        #else
        self
        #endif
    }
}
