import Foundation

class ConfigManager {
    static let shared = ConfigManager()
    
    private let userDefaults = UserDefaults.standard
    private let apiKeyKey = "GeminiAPIKey"
    
    private init() {}
    
    var geminiAPIKey: String {
        get {
            return userDefaults.string(forKey: apiKeyKey) ?? ""
        }
        set {
            userDefaults.set(newValue, forKey: apiKeyKey)
        }
    }
    
    var isAPIKeyConfigured: Bool {
        return !geminiAPIKey.isEmpty && geminiAPIKey != "TU_API_KEY_AQUI"
    }
    
    var geminiEndpoint: String {
        return "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent"
    }
}
