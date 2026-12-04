import Foundation

enum PurchaseScenario: String, CaseIterable, Identifiable {
    case success
    case failure
    case nothingToRestore

    var id: String { rawValue }

    var title: String {
        switch self {
        case .success: "Success"
        case .failure: "Failure"
        case .nothingToRestore: "Nothing to restore"
        }
    }
}

@MainActor
final class DebugSettings: ObservableObject {
    static let shared = DebugSettings()

    @Published var scenario: PurchaseScenario = .success
}
