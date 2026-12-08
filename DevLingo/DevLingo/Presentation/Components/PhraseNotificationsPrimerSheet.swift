import SwiftUI

/// In-context notification ask, shown once right after the user's first learned phrase
/// (it replaced the onboarding "notifications per day" question). Explains what the
/// notifications bring, then ONE neutral button that always leads to the system dialog
/// (guideline 5.1.1(iv): no "not now" next to the primer).
struct PhraseNotificationsPrimerSheet: View {
    // MARK: - Properties

    /// Called with the permission outcome after the system prompt resolves.
    let onFinished: (Bool) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isRequesting = false

    // MARK: - Body

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            VStack(spacing: AppSpacing.lg) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(AppColors.primary.opacity(0.15))
                        .frame(width: 96, height: 96)

                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(AppColors.primary)
                }

                Text(String(localized: "onboarding.notifications_title"))
                    .font(AppFonts.title2)
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.center)

                VStack(spacing: AppSpacing.xs) {
                    Text(String(localized: "onboarding.notifications_subtitle"))
                        .font(AppFonts.subheadline)
                        .foregroundStyle(AppColors.textSecondary)
                    Text(String(localized: "onboarding.notifications_spread"))
                        .font(AppFonts.footnote)
                        .foregroundStyle(AppColors.textTertiary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppSpacing.md)

                Spacer()

                Button {
                    requestPermission()
                } label: {
                    Group {
                        if isRequesting {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text(String(localized: "reminder.primer.continue"))
                                .font(.system(size: 17, weight: .semibold))
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(AppColors.primary)
                    .clipShape(Capsule())
                }
                .disabled(isRequesting)
                .accessibilityIdentifier("phrase.notifications.primer.continue")
            }
            .padding(.horizontal, AppSpacing.screenPadding)
            .padding(.bottom, AppSpacing.xl)
        }
        .interactiveDismissDisabled(isRequesting)
    }

    // MARK: - Actions

    private func requestPermission() {
        guard !isRequesting else { return }
        isRequesting = true
        HapticManager.lightImpact()

        Task {
            let granted = await NotificationService.shared.requestPermission()
            AnalyticsService.permissionResult(kind: "notifications", granted: granted)
            if granted {
                AnalyticsService.feature("phrase_notifications_enabled", source: "first_learned")
                HapticManager.success()
            }

            isRequesting = false
            dismiss()
            onFinished(granted)
        }
    }
}
