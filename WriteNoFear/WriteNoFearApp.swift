import SwiftUI

@main
struct WriteNoFearApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        MenuBarExtra("WriteNoFear", systemImage: "text.book.closed") {
            ContentView()
        }
    }
}
