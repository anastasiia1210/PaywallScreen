import Foundation

struct Feature: Identifiable {
    let icon: String
    let title: String
    let subtitle: String

    var id: String { title }

    static let all: [Feature] = [
        Feature(icon: "batteryblock", title: "500+ curated pieces", subtitle: "Hand-picked for each build set"),
        Feature(icon: "truck.box", title: "Free shipping, monthly", subtitle: "New crate at your door every month"),
        Feature(icon: "book.closed", title: "Exclusive build guides", subtitle: "Step-by-step in the companion app"),
        Feature(icon: "checkmark", title: "Cancel anytime", subtitle: "No questions, no fees")
    ]
}
