import SwiftUI

/// Onboarding flow — 2 benefit screens, no questions. The closable paywall slides in
/// after it (`DevLingoApp.presentPostOnboardingPaywall`), never as a step of the marker.
struct OnboardingView: View {
    // MARK: - Properties

    @StateObject private var viewModel = OnboardingViewModel()
    @AppStorage(StorageKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false

    // MARK: - Body

    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                progressDots
                    .padding(.top, AppSpacing.xl)

                TabView(selection: $viewModel.currentPage) {
                    ForEach(viewModel.pages) { page in
                        pageView(page).tag(page.rawValue)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: viewModel.currentPage)
                .onAppear { viewModel.logStepViewed() }
                .onChange(of: viewModel.currentPage) { _, _ in
                    viewModel.logStepViewed()
                }

                bottomButton
                    .padding(.horizontal, AppSpacing.screenPadding)
                    .padding(.bottom, AppSpacing.xxl)
            }
        }
    }

    // MARK: - Progress Dots

    private var progressDots: some View {
        HStack(spacing: AppSpacing.sm) {
            ForEach(0..<viewModel.totalPages, id: \.self) { index in
                Capsule()
                    .fill(index <= viewModel.currentPage ? AppColors.primary : AppColors.surfaceTertiary)
                    .frame(width: index == viewModel.currentPage ? 24 : 8, height: 8)
                    .animation(.spring(response: 0.3), value: viewModel.currentPage)
            }
        }
    }

    // MARK: - Pages

    @ViewBuilder
    private func pageView(_ page: OnboardingViewModel.Page) -> some View {
        switch page {
        case .phrases:
            benefitPage(
                icon: "chevron.left.forwardslash.chevron.right",
                title: String(localized: "onboarding.benefit.phrases.title"),
                subtitle: String(localized: "onboarding.benefit.phrases.subtitle")
            ) {
                categoryGrid
            }
        case .practice:
            benefitPage(
                icon: "speaker.wave.2.fill",
                title: String(localized: "onboarding.benefit.practice.title"),
                subtitle: String(localized: "onboarding.benefit.practice.subtitle")
            ) {
                samplePhraseCard
            }
        }
    }

    private func benefitPage<Visual: View>(
        icon: String,
        title: String,
        subtitle: String,
        @ViewBuilder visual: () -> Visual
    ) -> some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer(minLength: AppSpacing.lg)

            Image(systemName: icon)
                .font(.system(size: 52, weight: .semibold))
                .foregroundStyle(AppColors.primary)

            VStack(spacing: AppSpacing.md) {
                Text(title)
                    .font(AppFonts.title)
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(AppFonts.callout)
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, AppSpacing.screenPadding)

            visual()
                .padding(.horizontal, AppSpacing.screenPadding)

            Spacer(minLength: AppSpacing.lg)
        }
    }

    // MARK: - Visuals

    /// The situations the phrases cover — real categories of the app.
    private var categoryGrid: some View {
        let categories: [PhraseCategory] = [.standup, .codeReview, .pullRequests, .slack]
        return LazyVGrid(
            columns: [GridItem(.flexible(), spacing: AppSpacing.md), GridItem(.flexible(), spacing: AppSpacing.md)],
            spacing: AppSpacing.md
        ) {
            ForEach(categories) { category in
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: category.icon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(category.color)
                        .frame(width: 22)
                    Text(category.label)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(AppColors.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.md)
                .background(AppColors.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppSpacing.cornerRadius))
            }
        }
    }

    /// A real phrase as it appears in the app: English, translation, listen + learned.
    @ViewBuilder
    private var samplePhraseCard: some View {
        if let phrase = viewModel.samplePhrase {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text(phrase.english)
                    .font(AppFonts.phraseEnglish)
                    .foregroundStyle(AppColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(phrase.translation(for: viewModel.language))
                    .font(AppFonts.phraseTranslation)
                    .foregroundStyle(AppColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: AppSpacing.sm) {
                    sampleChip(icon: "speaker.wave.2.fill", label: String(localized: "phrase.listen"), tint: AppColors.primary)
                    sampleChip(icon: "checkmark.circle.fill", label: String(localized: "phrase.learned"), tint: AppColors.secondary)
                    Spacer(minLength: 0)
                }
            }
            .padding(AppSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppSpacing.cornerRadiusLarge))
            .accessibilityElement(children: .combine)
        }
    }

    private func sampleChip(icon: String, label: String, tint: Color) -> some View {
        HStack(spacing: AppSpacing.xs) {
            Image(systemName: icon)
            Text(label)
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(tint.opacity(0.15))
        .clipShape(Capsule())
    }

    // MARK: - Bottom Button

    private var bottomButton: some View {
        Button {
            if viewModel.isLastPage {
                viewModel.completeOnboarding()
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    hasCompletedOnboarding = true
                }
            } else {
                viewModel.nextPage()
            }
        } label: {
            Text(viewModel.isLastPage
                 ? String(localized: "onboarding.start")
                 : String(localized: "onboarding.next"))
                .font(AppFonts.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.lg)
                .background(AppColors.primary)
                .clipShape(RoundedRectangle(cornerRadius: AppSpacing.cornerRadiusLarge))
        }
        .accessibilityIdentifier("onboarding.primary")
        .pressAnimation()
    }
}
