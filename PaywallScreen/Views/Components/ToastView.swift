import SwiftUI

struct ToastView: View {
    let toast: Toast
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: iconName)
                .font(.system(size: 16, weight: .semibold))
            Text(toast.message)
                .font(.system(size: 14, weight: .medium))
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(color)
                .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
        )
        .onTapGesture(perform: onTap)
        .accessibilityElement(children: .combine)
    }

    private var iconName: String {
        switch toast.style {
        case .success: "checkmark.circle.fill"
        case .error: "exclamationmark.triangle.fill"
        case .info: "info.circle.fill"
        }
    }

    private var color: Color {
        switch toast.style {
        case .success: Theme.success
        case .error: Theme.error
        case .info: Theme.info
        }
    }
}
