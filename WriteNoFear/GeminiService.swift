import Foundation

class GeminiService {
    static let shared = GeminiService()
    
    private init() {}
    
    struct GeminiRequest: Codable {
        let contents: [Content]
        
        struct Content: Codable {
            let parts: [Part]
            
            struct Part: Codable {
                let text: String
            }
        }
    }
    
    struct GeminiResponse: Codable {
        let candidates: [Candidate]
        
        struct Candidate: Codable {
            let content: Content
            
            struct Content: Codable {
                let parts: [Part]
                
                struct Part: Codable {
                    let text: String
                }
            }
        }
    }
    
    func correctText(_ text: String) async throws -> String {
        print("🤖 GeminiService: Starting correction for text: '\(text)'")
        
        // Validar que tenemos API Key
        let apiKey = ConfigManager.shared.geminiAPIKey
        if apiKey == "TU_API_KEY_AQUI" || apiKey.isEmpty {
            print("❌ GeminiService: API Key not configured")
            throw GeminiError.invalidAPIKey
        }
        
        // Crear el prompt optimizado para corrección
        let prompt = """
        Please correct any grammar, spelling, and punctuation errors in the following text. Return ONLY the corrected text without any explanations, quotes, or additional commentary. If the text has no errors, return it unchanged.
        
        Text to correct: "\(text)"
        """
        
        // Preparar la request
        let requestBody = GeminiRequest(
            contents: [
                GeminiRequest.Content(
                    parts: [
                        GeminiRequest.Content.Part(text: prompt)
                    ]
                )
            ]
        )
        
        // Configurar URL con API Key
        let urlString = "\(ConfigManager.shared.geminiEndpoint)?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            throw GeminiError.invalidURL
        }
        
        // Crear request HTTP con timeout
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 8.0 // 8 segundos timeout
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            print("❌ GeminiService: Error encoding request: \(error)")
            throw GeminiError.encodingError
        }
        
        // Hacer la llamada a la API
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Verificar respuesta HTTP
            if let httpResponse = response as? HTTPURLResponse {
                print("🌐 GeminiService: HTTP Status: \(httpResponse.statusCode)")
                
                if httpResponse.statusCode != 200 {
                    if let errorString = String(data: data, encoding: .utf8) {
                        print("❌ GeminiService: API Error: \(errorString)")
                    }
                    throw GeminiError.apiError(httpResponse.statusCode)
                }
            }
            
            // Decodificar respuesta
            let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)
            
            // Extraer texto corregido
            guard let correctedText = geminiResponse.candidates.first?.content.parts.first?.text else {
                throw GeminiError.noResponse
            }
            
            let cleanedText = correctedText
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\"", with: "") // Quitar comillas si las hay
            
            print("✅ GeminiService: Correction completed: '\(cleanedText)'")
            
            return cleanedText
            
        } catch let error as GeminiError {
            throw error
        } catch {
            print("❌ GeminiService: Network error: \(error)")
            throw GeminiError.networkError(error)
        }
    }
}

enum GeminiError: Error, LocalizedError {
    case invalidURL
    case encodingError
    case apiError(Int)
    case noResponse
    case networkError(Error)
    case invalidAPIKey
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL inválida para la API de Gemini"
        case .encodingError:
            return "Error codificando la petición"
        case .apiError(let code):
            return "Error de API de Gemini: \(code)"
        case .noResponse:
            return "No se recibió respuesta de Gemini"
        case .networkError(let error):
            return "Error de red: \(error.localizedDescription)"
        case .invalidAPIKey:
            return "API Key de Gemini no configurada"
        }
    }
}
