import Cocoa
import Foundation
import UserNotifications

class ServiceProvider: NSObject {
    
    override init() {
        super.init()
        print("✅ ServiceProvider: Initialized with Gemini AI")
    }
}

extension ServiceProvider {
    
    @objc func fixGrammar(_ pboard: NSPasteboard, userData: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        print("🚀 ServiceProvider: fixGrammar called with Gemini AI!")
        
        // Obtener texto del pasteboard
        guard let inputText = pboard.string(forType: .string), !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            error.pointee = "No se encontró texto para corregir" as NSString
            print("❌ ServiceProvider: No text found")
            return
        }
        
        let cleanInput = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        print("📝 ServiceProvider: Processing text: '\(cleanInput)'")
        
        // Usar RunLoop para hacer la operación síncrona
        var correctedText: String?
        var operationError: Error?
        let semaphore = DispatchSemaphore(value: 0)
        
        Task {
            do {
                let result = try await GeminiService.shared.correctText(cleanInput)
                correctedText = result
                print("✅ ServiceProvider: Gemini correction completed: '\(result)'")
            } catch {
                operationError = error
                print("❌ ServiceProvider: Gemini error: \(error)")
            }
            semaphore.signal()
        }
        
        // Esperar hasta 10 segundos por la respuesta
        let timeoutResult = semaphore.wait(timeout: .now() + 10)
        
        if timeoutResult == .timedOut {
            print("⏰ ServiceProvider: Operation timed out, using fallback")
            let fallbackResult = fallbackCorrection(cleanInput)
            updatePasteboard(pboard, with: fallbackResult, original: cleanInput)
            error.pointee = "Timeout - se usó corrección básica" as NSString
            return
        }
        
        // Procesar resultado
        if let result = correctedText {
            updatePasteboard(pboard, with: result, original: cleanInput)
        } else if let err = operationError {
            print("❌ ServiceProvider: Using fallback due to error: \(err)")
            let fallbackResult = fallbackCorrection(cleanInput)
            updatePasteboard(pboard, with: fallbackResult, original: cleanInput)
            error.pointee = "Error de AI - se usó corrección básica: \(err.localizedDescription)" as NSString
        } else {
            // Caso extremo
            updatePasteboard(pboard, with: cleanInput, original: cleanInput)
            error.pointee = "Error desconocido" as NSString
        }
    }
    
    private func updatePasteboard(_ pboard: NSPasteboard, with text: String, original: String) {
        pboard.clearContents()
        let success = pboard.setString(text, forType: .string)
        
        if success {
            print("✅ ServiceProvider: Pasteboard updated successfully")
            print("   Original: '\(original)'")
            print("   Final: '\(text)'")
            saveToHistory(original: original, corrected: text)
        } else {
            print("❌ ServiceProvider: Failed to update pasteboard")
        }
    }
    
    private func fallbackCorrection(_ text: String) -> String {
        print("🔄 ServiceProvider: Using fallback correction")
        
        // Correcciones básicas como respaldo
        let corrections: [(String, String)] = [
            ("teh", "the"),
            ("recieve", "receive"),
            ("seperate", "separate"),
            ("definately", "definitely"),
            ("occured", "occurred"),
            ("accomodate", "accommodate"),
            ("wich", "which"),
            ("thier", "their")
        ]
        
        var result = text
        for (wrong, correct) in corrections {
            result = result.replacingOccurrences(of: wrong, with: correct, options: .caseInsensitive)
        }
        
        // Si no hubo cambios, devolver texto original
        return result == text ? text : result
    }
    
    private func saveToHistory(original: String, corrected: String) {
        print("💾 ServiceProvider: Saving to history")
        // Aquí implementarías SwiftData o Core Data
        // Por ahora solo log
        if original != corrected {
            print("   Saved correction: '\(original)' → '\(corrected)'")
        }
    }
    
    private func showError(_ message: String) {
        print("⚠️ Error: \(message)")

        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional:
                self.deliverNotification(message: message)
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    if granted {
                        self.deliverNotification(message: message)
                    }
                }
            case .denied, .ephemeral:
                break
            @unknown default:
                break
            }
        }
    }

    private func deliverNotification(message: String) {
        let content = UNMutableNotificationContent()
        content.title = "WriteNoFear"
        content.body = message
        content.sound = .default

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}