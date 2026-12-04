import Foundation

struct Toast: Equatable, Identifiable {
    enum Style {
        case success
        case error
        case info
    }

    let id = UUID()
    let style: Style
    let message: String
}
