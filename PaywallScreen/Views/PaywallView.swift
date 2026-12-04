import SwiftUI

struct PaywallView: View {
    @StateObject private var viewModel = PaywallViewModel()

    var body: some View {
        GeometryReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Image("Hero")
                        .resizable()
                        .scaledToFill()
                        .frame(height: 210)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .accessibilityHidden(true)
                    header
                        .padding(.top, 4)
                    features
                        .padding(.top, 20)
                    Spacer(minLength: 24)
                    bottomSection
                        .padding(.bottom, 8)
                }
                .frame(minHeight: proxy.size.height)
            }
        }
        .background(background)
        .overlay(alignment: .topTrailing) {
            CloseButton(action: viewModel.close)
                .disabled(viewModel.isBusy)
                .padding(.trailing, 10)
                .padding(.top, -10)
        }
        .overlay(alignment: .top) {
            if let toast = viewModel.toast {
                ToastView(toast: toast, onTap: viewModel.dismissToast)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.toast)
        .debugMenu(onResetPurchase: viewModel.resetPurchase)
    }

    private var background: some View {
        LinearGradient(
            stops: [
                .init(color: .white, location: 0),
                .init(color: .white, location: 0.3),
                .init(color: Theme.background, location: 0.55)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("Premium Bricks")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            Text("A curated crate of LEGO pieces, delivered\nto your door every month.")
                .font(.system(size: 15))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(viewModel.features) { feature in
                FeatureRow(feature: feature)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 48)
    }

    private var bottomSection: some View {
        VStack(spacing: 12) {
            ForEach(viewModel.plans) { plan in
                PlanCard(
                    plan: plan,
                    isSelected: plan == viewModel.selectedPlan,
                    action: { viewModel.select(plan) }
                )
                .disabled(viewModel.isInteractionDisabled)
            }

            PrimaryButton(
                title: viewModel.ctaTitle,
                isLoading: viewModel.state == .purchasing,
                action: viewModel.purchase
            )
            .disabled(viewModel.isInteractionDisabled)
            .padding(.top, 4)

            Text("Auto-renews at the price above until canceled in Settings.\nCancel at least 24h before renewal.")
                .font(.system(size: 12))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)

            FooterLinks(
                isRestoring: viewModel.state == .restoring,
                isRestoreDisabled: viewModel.isInteractionDisabled,
                onRestore: viewModel.restore,
                onTerms: viewModel.openTerms,
                onPrivacy: viewModel.openPrivacyPolicy
            )
            .disabled(viewModel.isBusy)
            .padding(.top, 8)
        }
        .padding(.horizontal, 16)
    }
}

#Preview {
    PaywallView()
}
