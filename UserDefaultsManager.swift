import Foundation

// MARK: - User Defaults Keys
enum UserDefaultsKeys {
    static let hasCompletedOnboarding = "hasCompletedOnboarding"
    static let userId = "userId"
    static let userEmail = "userEmail"
    static let lastSyncDate = "lastSyncDate"
    static let preferredCurrency = "preferredCurrency"
}

// MARK: - User Defaults Manager
class UserDefaultsManager {
    static let shared = UserDefaultsManager()
    private let defaults = UserDefaults.standard
    
    private init() {}
    
    // Onboarding
    var hasCompletedOnboarding: Bool {
        get { defaults.bool(forKey: UserDefaultsKeys.hasCompletedOnboarding) }
        set { defaults.set(newValue, forKey: UserDefaultsKeys.hasCompletedOnboarding) }
    }
    
    // User Info
    var userId: String? {
        get { defaults.string(forKey: UserDefaultsKeys.userId) }
        set { defaults.set(newValue, forKey: UserDefaultsKeys.userId) }
    }
    
    var userEmail: String? {
        get { defaults.string(forKey: UserDefaultsKeys.userEmail) }
        set { defaults.set(newValue, forKey: UserDefaultsKeys.userEmail) }
    }
    
    // Sync
    var lastSyncDate: Date? {
        get { defaults.object(forKey: UserDefaultsKeys.lastSyncDate) as? Date }
        set { defaults.set(newValue, forKey: UserDefaultsKeys.lastSyncDate) }
    }
    
    // Preferences
    var preferredCurrency: String {
        get { defaults.string(forKey: UserDefaultsKeys.preferredCurrency) ?? "USD" }
        set { defaults.set(newValue, forKey: UserDefaultsKeys.preferredCurrency) }
    }
    
    // Clear all data (for logout)
    func clearAllData() {
        let domain = Bundle.main.bundleIdentifier!
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()
    }
}
