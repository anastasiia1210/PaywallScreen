import Foundation

enum Plan: String, CaseIterable, Identifiable {
    case yearly
    case monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .yearly: "Yearly"
        case .monthly: "Monthly"
        }
    }

    var price: String {
        switch self {
        case .yearly: "$129.99"
        case .monthly: "$14.99"
        }
    }

    var subtitle: String {
        switch self {
        case .yearly: "$10.83 / month | Save 30%"
        case .monthly: "7-day free trial, then billed monthly"
        }
    }

    var badge: String? {
        switch self {
        case .yearly: "BEST VALUE"
        case .monthly: nil
        }
    }

    var hasTrial: Bool { self == .monthly }

    var ctaTitle: String {
        hasTrial ? "Start Free Trial" : "Continue"
    }
}
