import SwiftUI

struct ContentView: View {
    @State private var isConfigured: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("WriteNoFear")
                .font(.headline)
                .fontWeight(.semibold)
            
            // Estado de la API
            HStack {
                Image(systemName: isConfigured ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundColor(isConfigured ? .green : .orange)
                
                Text(isConfigured ? "AI correction active" : "Setup required")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 8) {
                Text("How to use:")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("1. Select text in any app")
                    .font(.caption)
                
                Text("2. Right-click → Services → 'Fix Grammar'")
                    .font(.caption)
            }
            
            Divider()
            
            VStack(spacing: 8) {
                Button("Settings") {
                    WindowManager.shared.openSettingsWindow()
                    checkAPIKeyStatus() // Actualizar después de un momento
                }
                .buttonStyle(.bordered)
                
                Button("Quit WriteNoFear") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 250)
        .onAppear {
            checkAPIKeyStatus()
        }
    }
    
    private func checkAPIKeyStatus() {
        isConfigured = ConfigManager.shared.isAPIKeyConfigured
    }
}

#Preview {
    ContentView()
}
