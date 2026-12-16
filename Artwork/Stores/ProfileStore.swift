import Foundation

@MainActor
final class ProfileStore {

    static let shared = ProfileStore()

    private(set) var profile: UserProfile
    private(set) var orderCount: Int

    var notificationsEnabled: Bool {
        didSet { defaults.set(notificationsEnabled, forKey: Key.notifications) }
    }

    private let defaults: UserDefaults

    private enum Key {
        static let profile = "userProfile"
        static let orderCount = "orderCount"
        static let notifications = "notificationsEnabled"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Key.profile),
           let saved = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = saved
        } else {
            profile = .empty
        }
        orderCount = defaults.integer(forKey: Key.orderCount)
        notificationsEnabled = defaults.bool(forKey: Key.notifications)
    }

    func update(_ newProfile: UserProfile) {
        profile = newProfile
        guard let data = try? JSONEncoder().encode(newProfile) else { return }
        defaults.set(data, forKey: Key.profile)
    }

    func recordOrder() {
        orderCount += 1
        defaults.set(orderCount, forKey: Key.orderCount)
    }
}
