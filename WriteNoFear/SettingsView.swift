import SwiftUI

struct SettingsView: View {
    @State private var apiKey: String = ""
    @State private var isConfigured: Bool = false
    @State private var showingSaved: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "text.book.closed")
                    .font(.system(size: 40))
                    .foregroundColor(.blue)
                
                Text("WriteNoFear Settings")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            Divider()
            
            // API Key Configuration
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Gemini API Configuration")
                        .font(.headline)
                    
                    Spacer()
                    
                    HStack {
                        Image(systemName: isConfigured ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(isConfigured ? .green : .orange)
                        
                        Text(isConfigured ? "Configured" : "Not Configured")
                            .font(.caption)
                            .foregroundColor(isConfigured ? .green : .orange)
                    }
                }
                
                Text("Enter your Google Gemini API key to enable AI-powered grammar correction:")
                    .font(.body)
                    .foregroundColor(.secondary)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("API Key:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    SecureField("AIzaSyC...", text: $apiKey)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(.body, design: .monospaced))
                        .onChange(of: apiKey) { oldValue, newValue in
                            showingSaved = false
                        }
                    
                    HStack {
                        Button("Save API Key") {
                            ConfigManager.shared.geminiAPIKey = apiKey
                            checkAPIKeyStatus()
                            showingSaved = true
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                showingSaved = false
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(apiKey.isEmpty)
                        
                        if showingSaved {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Saved!")
                                    .foregroundColor(.green)
                            }
                            .font(.caption)
                        }
                        
                        Spacer()
                        
                        Link("Get API Key →", destination: URL(string: "https://makersuite.google.com/app/apikey")!)
                            .font(.body)
                    }
                }
                
                // Instructions
                VStack(alignment: .leading, spacing: 4) {
                    Text("How to get your API Key:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("1. Visit Google AI Studio (link above)")
                        Text("2. Sign in with your Google account")
                        Text("3. Create a new API key")
                        Text("4. Copy and paste it here")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            .cornerRadius(8)
            
            Divider()
            
            // Usage Instructions
            VStack(alignment: .leading, spacing: 8) {
                Text("How to use WriteNoFear:")
                    .font(.headline)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("1.")
                            .fontWeight(.medium)
                        Text("Select text in any application")
                    }
                    
                    HStack {
                        Text("2.")
                            .fontWeight(.medium)
                        Text("Right-click → Services → 'Fix Grammar'")
                    }
                    
                    HStack {
                        Text("3.")
                            .fontWeight(.medium)
                        Text("The text will be automatically corrected!")
                    }
                }
                .font(.body)
            }
            
            Spacer()
            
            // Bottom buttons
            HStack {
                Button("Test API Key") {
                    testAPIKey()
                }
                .disabled(!isConfigured)
                
                Spacer()
                
                Button("Close") {
                    WindowManager.shared.closeSettingsWindow()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 500, height: 600)
        .onAppear {
            loadCurrentAPIKey()
        }
    }
    
    private func loadCurrentAPIKey() {
        apiKey = ConfigManager.shared.geminiAPIKey
        checkAPIKeyStatus()
    }
    
    private func checkAPIKeyStatus() {
        isConfigured = ConfigManager.shared.isAPIKeyConfigured
    }
    
    private func testAPIKey() {
        // Opcional: función para probar la API key
        Task {
            do {
                let testResult = try await GeminiService.shared.correctText("This is a test.")
                print("✅ API Key test successful: \(testResult)")
            } catch {
                print("❌ API Key test failed: \(error)")
            }
        }
    }
}

#Preview {
    SettingsView()
}
