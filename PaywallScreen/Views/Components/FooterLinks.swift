import SwiftUI

struct FooterLinks: View {
    let isRestoring: Bool
    let isRestoreDisabled: Bool
    let onRestore: () -> Void
    let onTerms: () -> Void
    let onPrivacy: () -> Void

    var body: some View {
        HStack {
            Button(action: onRestore) {
                Text("Restore Purchases")
                    .opacity(isRestoring ? 0 : 1)
                    .overlay {
                        if isRestoring {
                            ProgressView()
                                .controlSize(.small)
                        }
                    }
            }
            .disabled(isRestoreDisabled)

            Spacer()

            Button("Terms of Use", action: onTerms)

            Spacer()

            Button("Privacy Policy", action: onPrivacy)
        }
        .font(.system(size: 13))
        .tint(Theme.accent)
        .padding(.horizontal, 8)
    }
}
