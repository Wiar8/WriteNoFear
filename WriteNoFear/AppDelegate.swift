import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {
    private var serviceProvider: ServiceProvider!

    func applicationDidFinishLaunching(_ notification: Notification) {
        print("✅ AppDelegate: Application started")
        
        // Inicializar el proveedor de servicios
        serviceProvider = ServiceProvider()
        NSApp.servicesProvider = serviceProvider
        
        // Configurar como aplicación de barra de menú
        NSApp.setActivationPolicy(.accessory)
        
        // Actualizar servicios dinámicos
        NSUpdateDynamicServices()
        
        print("✅ AppDelegate: Service provider configured")
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        print("👋 AppDelegate: Application terminating")
    }
}
