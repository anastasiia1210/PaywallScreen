import Foundation

enum PurchaseError: LocalizedError {
    case failed

    var errorDescription: String? {
        "Something went wrong. Please try again."
    }
}

@MainActor
protocol PurchaseServiceProtocol {
    func purchase(_ plan: Plan) async throws
    func restore() async throws -> Bool
}

@MainActor
final class MockPurchaseService: PurchaseServiceProtocol {
    private let settings: DebugSettings
    private let delay: UInt64

    init(settings: DebugSettings? = nil, delay: UInt64 = 1_500_000_000) {
        self.settings = settings ?? .shared
        self.delay = delay
    }

    func purchase(_ plan: Plan) async throws {
        try await Task.sleep(nanoseconds: delay)
        if settings.scenario == .failure {
            throw PurchaseError.failed
        }
    }

    func restore() async throws -> Bool {
        try await Task.sleep(nanoseconds: delay)
        switch settings.scenario {
        case .success: return true
        case .nothingToRestore: return false
        case .failure: throw PurchaseError.failed
        }
    }
}
