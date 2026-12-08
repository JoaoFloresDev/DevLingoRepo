import SwiftUI

/// ViewModel for the Onboarding flow — benefit screens only, no questions.
///
/// The old questions (native language, translations on/off, notifications per day) are
/// settings now: the translation language comes from the device, translations start
/// visible, phrase notifications default to 2 a day, and the notification permission is
/// asked in context after the first learned phrase (see `HomeViewModel`).
@MainActor
final class OnboardingViewModel: ObservableObject {
    // MARK: - Types

    enum Page: Int, CaseIterable, Identifiable {
        case phrases
        case practice

        var id: Int { rawValue }

        /// Stable analytics id — survives reorders.
        var stepID: String {
            switch self {
            case .phrases: return "phrases"
            case .practice: return "practice"
            }
        }
    }

    // MARK: - Constants

    static let defaultNotificationCount = 2

    // MARK: - Published

    @Published var currentPage = 0

    // MARK: - Properties

    private let storage = StorageService.shared
    let pages = Page.allCases
    let language = UserLanguage.deviceDefault

    var totalPages: Int { pages.count }
    var isLastPage: Bool { currentPage >= totalPages - 1 }

    /// A real standup phrase shown on the practice page, translated to the device language.
    var samplePhrase: Phrase? {
        PhraseService.shared.phrases(for: .standup).first
    }

    // MARK: - Actions

    func nextPage() {
        guard !isLastPage else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            currentPage += 1
        }
        HapticManager.lightImpact()
    }

    func logStepViewed() {
        guard pages.indices.contains(currentPage) else { return }
        AnalyticsService.onboardingStepViewed(step: currentPage + 1, stepID: pages[currentPage].stepID)
    }

    func completeOnboarding() {
        // Defaults that used to be onboarding answers — all editable in Profile.
        storage.setString(language.code, forKey: StorageKeys.selectedLanguage)
        storage.setBool(true, forKey: StorageKeys.showTranslations)
        storage.setInt(Self.defaultNotificationCount, forKey: StorageKeys.phraseNotificationsCount)
        // Off until the user grants the permission in context (first learned phrase or Profile).
        storage.setBool(false, forKey: StorageKeys.notificationsEnabled)
        storage.setBool(true, forKey: StorageKeys.hasCompletedOnboarding)

        AnalyticsService.onboardingCompleted(language: language.code)
        HapticManager.success()
    }
}
