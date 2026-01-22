import Foundation

enum AppConfig {
    // Environment
    static var environment: Environment {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }
    
    // API Configuration
    static var apiBaseURL: String {
        switch environment {
        case .development:
            return "http://localhost:3000/api"
        case .production:
            return "https://your-production-api.com/api"
        }
    }
    
    // Feature Flags
    static let enableLogging = true
    static let enableAnalytics = false
    static let enableCaching = true
    
    // App Version
    static var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    static var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}

enum Environment {
    case development
    case production
}

// MARK: - Logger
class Logger {
    static func log(_ message: String, level: LogLevel = .info) {
        guard AppConfig.enableLogging else { return }
        
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        print("[\(timestamp)] [\(level.rawValue)] \(message)")
    }
    
    static func error(_ message: String, error: Error? = nil) {
        log(message, level: .error)
        if let error = error {
            log("Error details: \(error.localizedDescription)", level: .error)
        }
    }
}

enum LogLevel: String {
    case debug = "DEBUG"
    case info = "INFO"
    case warning = "WARNING"
    case error = "ERROR"
}
