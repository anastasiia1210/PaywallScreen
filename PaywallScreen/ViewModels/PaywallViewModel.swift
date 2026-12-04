import Combine
import Foundation

enum PaywallState {
    case idle
    case purchasing
    case restoring
    case purchased
}

@MainActor
final class PaywallViewModel: ObservableObject {
    @Published private(set) var selectedPlan: Plan = .monthly
    @Published private(set) var state: PaywallState = .idle
    @Published private(set) var toast: Toast?

    let plans: [Plan] = Plan.allCases
    let features: [Feature] = Feature.all

    private let purchaseService: PurchaseServiceProtocol
    private var toastTask: Task<Void, Never>?

    init(purchaseService: PurchaseServiceProtocol? = nil) {
        self.purchaseService = purchaseService ?? MockPurchaseService()
    }

    var isBusy: Bool {
        state == .purchasing || state == .restoring
    }

    var isPurchased: Bool {
        state == .purchased
    }

    var isInteractionDisabled: Bool {
        isBusy || isPurchased
    }

    var ctaTitle: String {
        isPurchased ? "Subscribed" : selectedPlan.ctaTitle
    }

    func select(_ plan: Plan) {
        guard !isInteractionDisabled, plan != selectedPlan else { return }
        selectedPlan = plan
        log("Selected plan: \(plan.title)")
    }

    func purchase() {
        guard !isInteractionDisabled else { return }
        let plan = selectedPlan
        state = .purchasing
        log("Purchase started: \(plan.title)")

        Task {
            do {
                try await purchaseService.purchase(plan)
                state = .purchased
                let message = plan.hasTrial
                    ? "Free trial started. \(plan.title) plan is active."
                    : "Subscribed to \(plan.title) plan."
                log("Purchase succeeded: \(plan.title)")
                showToast(.success, message)
            } catch {
                state = .idle
                log("Purchase failed: \(error.localizedDescription)")
                showToast(.error, "Purchase failed. \(error.localizedDescription)")
            }
        }
    }

    func restore() {
        guard !isInteractionDisabled else { return }
        state = .restoring
        log("Restore started")

        Task {
            do {
                let restored = try await purchaseService.restore()
                if restored {
                    state = .purchased
                    log("Restore succeeded")
                    showToast(.success, "Purchases restored.")
                } else {
                    state = .idle
                    log("Nothing to restore")
                    showToast(.info, "No previous purchases found.")
                }
            } catch {
                state = .idle
                log("Restore failed: \(error.localizedDescription)")
                showToast(.error, "Restore failed. \(error.localizedDescription)")
            }
        }
    }

    func close() {
        log("Close tapped")
        showToast(.info, "Paywall closed.")
    }

    func openTerms() {
        log("Terms of Use tapped")
        showToast(.info, "Opening Terms of Use…")
    }

    func openPrivacyPolicy() {
        log("Privacy Policy tapped")
        showToast(.info, "Opening Privacy Policy…")
    }

    func resetPurchase() {
        state = .idle
        log("Purchase state reset")
    }

    func dismissToast() {
        toastTask?.cancel()
        toast = nil
    }

    private func showToast(_ style: Toast.Style, _ message: String) {
        toastTask?.cancel()
        toast = Toast(style: style, message: message)
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            guard !Task.isCancelled else { return }
            self?.dismissToast()
        }
    }

    private func log(_ message: String) {
        print("[Paywall] \(message)")
    }
}
