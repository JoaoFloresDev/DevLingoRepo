import Foundation

/// UserDefaults storage keys.
enum StorageKeys {
    // MARK: - Onboarding
    static let hasCompletedOnboarding = "hasCompletedOnboarding"

    // MARK: - Language
    static let selectedLanguage = "selectedLanguage"

    // MARK: - Daily Phrases
    static let todayPhraseIDs = "todayPhraseIDs"
    static let todayDate = "todayDate"
    static let completedPhraseIDs = "completedPhraseIDs"
    static let savedPhraseIDs = "savedPhraseIDs"
    static let shownPhraseIDs = "shownPhraseIDs"

    // MARK: - Streak
    static let currentStreak = "currentStreak"
    static let longestStreak = "longestStreak"
    static let lastActiveDate = "lastActiveDate"

    // MARK: - Stats
    static let totalPhrasesLearned = "totalPhrasesLearned"
    static let phrasesByCategory = "phrasesByCategory"
    static let phrasesByDifficulty = "phrasesByDifficulty"

    // MARK: - Notifications
    static let notificationsEnabled = "notificationsEnabled"
    static let dailyReminderTime = "dailyReminderTime"

    // MARK: - Streak Reminder
    static let streakReminderEnabled = "streakReminderEnabled"
    static let streakReminderTime = "streakReminderTime"
    static let streakReminderCardDismissed = "streakReminderCardDismissed"

    // MARK: - Launch
    /// App opens (LaunchCounter). The key predates the type — renaming it resets every install's count.
    static let appOpenCount = "appOpenCount"

    // MARK: - Review Prompt
    /// Day the user last finished today's phrase set — the aha-moment counts once a day.
    static let lastDailySetCompletedDate = "lastDailySetCompletedDate"
    /// Last request of the app's own pre-kit review prompt; only read to hand it over to GambitCoreKit.
    static let legacyReviewRequestDate = "lastReviewRequestDate"

    // MARK: - Preferences
    static let showTranslations = "showTranslations"
    static let phraseNotificationsCount = "phraseNotificationsCount"
    static let hardPhraseIDs = "hardPhraseIDs"

    // MARK: - History
    static let phraseHistory = "phraseHistory"
    static let userProgress = "userProgress"

    // MARK: - Widget
    static let widgetPhrases = "widgetPhrases"
    static let widgetCurrentIndex = "widgetCurrentIndex"

    // MARK: - Appearance
    static let preferredColorScheme = "preferredColorScheme"
}
