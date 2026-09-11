import SwiftUI
import FirebaseCore
import GambitCoreKit

@main
struct DevLingoApp: App {
    // MARK: - Properties

    @AppStorage(StorageKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @AppStorage(StorageKeys.preferredColorScheme) private var appearanceModeRaw: String = AppearanceMode.dark.rawValue

    @StateObject private var purchaseService = PurchaseService.shared
    @State private var showLaunchPaywall = false
    @State private var paywallSource = "launch"

    private var appearanceMode: AppearanceMode {
        AppearanceMode(rawValue: appearanceModeRaw) ?? .dark
    }

    // MARK: - Init

    init() {
        FirebaseApp.configure()
        PhraseService.shared.loadPhrases()
        LaunchCounter.shared.increment()
        configureAppearance()
        configureReviewPrompt()
        applyDebugLaunchArguments()
    }

    // MARK: - Debug Launch Arguments

    /// QA hook: `-StreakShiftBack N` moves the recorded last practice day back N
    /// days, so streak extension (N=1) and break (N>=2) can be validated in the
    /// simulator without waiting real days. No-op in Release.
    private func applyDebugLaunchArguments() {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        guard let flagIndex = arguments.firstIndex(of: "-StreakShiftBack"),
              flagIndex + 1 < arguments.count,
              let days = Int(arguments[flagIndex + 1]) else { return }
        ProgressService.shared.debugShiftLastPractice(byDays: days)
        #endif
    }

    // MARK: - Review Prompt

    /// The rating is asked with the native prompt only, requested by GambitCoreKit's
    /// ReviewService right after the aha-moment (see HomeViewModel). No pre-prompt.
    private func configureReviewPrompt() {
        // The aha-moment (all of today's phrases learned) happens at most once a day, so
        // two of them already mean the user came back for the value on another day.
        ReviewService.shared.config = ReviewPromptConfig(minPositiveEvents: 2)
        ReviewService.shared.onEvent = { event in
            AnalyticsService.reviewPromptRequested(trigger: event.trigger.rawValue)
        }
        handOverLegacyReviewDate()
    }

    /// Before the kit, the app requested reviews on its own and stamped the date in the
    /// App Group defaults. The kit folds legacy request dates into its 90-day cooldown once,
    /// reading `gck.review.lastRequest` from standard defaults on its first positive event —
    /// put ours there first, or someone asked last month is asked again at the first aha-moment.
    private func handOverLegacyReviewDate() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: "gck.review.legacyMigrated"),
              let legacyDate = StorageService.shared.getDate(forKey: StorageKeys.legacyReviewRequestDate)
        else { return }
        if let kitDate = defaults.object(forKey: "gck.review.lastRequest") as? Date, kitDate >= legacyDate {
            return
        }
        defaults.set(legacyDate, forKey: "gck.review.lastRequest")
    }

    // MARK: - Body

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            }
            .preferredColorScheme(appearanceMode.colorScheme)
            .onOpenURL { url in
                AppRouter.shared.handle(url: url)
            }
            .fullScreenCover(isPresented: $showLaunchPaywall) {
                PaywallView(source: paywallSource)
            }
            .onAppear(perform: evaluateLaunchPaywall)
            .onChange(of: hasCompletedOnboarding) { _, completed in
                guard completed else { return }
                presentPostOnboardingPaywall()
            }
        }
    }

    // MARK: - Post-Onboarding Paywall

    /// Shown once, right after the user finishes onboarding (unless already premium).
    private func presentPostOnboardingPaywall() {
        guard FeatureFlags.premiumEnabled else { return }

        // Let the onboarding→main transition settle before covering it.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            guard !purchaseService.isPremium else { return }
            paywallSource = "post_onboarding"
            showLaunchPaywall = true
        }
    }

    // MARK: - Launch Paywall

    /// From `launchPaywallThreshold` opens onward, non-pro users get the paywall on launch.
    private func evaluateLaunchPaywall() {
        guard FeatureFlags.premiumEnabled,
              hasCompletedOnboarding,
              LaunchCounter.shared.count >= AppConstants.launchPaywallThreshold else { return }

        // Give StoreKit a beat to resolve entitlements before deciding (avoids flashing
        // the paywall to a subscriber whose isPremium hasn't loaded yet on cold launch).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            guard !purchaseService.isPremium else { return }
            paywallSource = "launch"
            showLaunchPaywall = true
        }
    }

    // MARK: - Appearance

    private func configureAppearance() {
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(AppColors.surface)
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance

        let navBarAppearance = UINavigationBarAppearance()
        navBarAppearance.configureWithOpaqueBackground()
        navBarAppearance.backgroundColor = UIColor(AppColors.background)
        navBarAppearance.titleTextAttributes = [.foregroundColor: UIColor.label]
        navBarAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.label]
        UINavigationBar.appearance().standardAppearance = navBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance
    }
}
