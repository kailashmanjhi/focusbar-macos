import SwiftUI

@main
struct FocusBarApp: App {
    var body: some Scene {
        Window("FocusBar", id: "main") {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}
