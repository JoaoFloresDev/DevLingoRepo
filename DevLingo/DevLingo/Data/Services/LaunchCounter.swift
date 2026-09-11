import Foundation

/// Counts app opens. Feeds the launch paywall threshold (`AppConstants.launchPaywallThreshold`)
/// and nothing else — the rating prompt does not look at launches.
final class LaunchCounter {
    // MARK: - Singleton

    static let shared = LaunchCounter()

    // MARK: - Properties

    private let storage = StorageService.shared

    /// App opens on this install so far.
    var count: Int {
        storage.getInt(forKey: StorageKeys.appOpenCount)
    }

    // MARK: - Init

    private init() {}

    // MARK: - Public

    /// Call once per cold launch.
    func increment() {
        storage.setInt(count + 1, forKey: StorageKeys.appOpenCount)
    }
}
