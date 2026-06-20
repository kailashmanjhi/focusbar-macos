import SwiftUI
import AppKit

struct WindowAccessor: NSViewRepresentable {
    var alwaysOnTop: Bool
    var hudMode: Bool
    
    @State private var hasSetInitialSize = false
    
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window {
                self.configureWindow(window)
                if !hasSetInitialSize {
                    // Center the window with default width 580 and height 72
                    let screenFrame = window.screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
                    let x = screenFrame.midX - 290
                    let y = screenFrame.midY - 36
                    window.setFrame(NSRect(x: x, y: y, width: 580, height: 72), display: true)
                    hasSetInitialSize = true
                }
            }
        }
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        if let window = nsView.window {
            self.configureWindow(window)
        }
    }
    
    private func configureWindow(_ window: NSWindow) {
        window.level = alwaysOnTop ? .floating : .normal
        window.isMovableByWindowBackground = true
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        
        // Enforce polished window size constraints for v1.0
        window.minSize = NSSize(width: 480, height: 64)
        window.maxSize = NSSize(width: 2000, height: 120)
        
        if hudMode {
            // HUD Mode: Clean borderless floating window
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.standardWindowButton(.closeButton)?.isHidden = true
            window.standardWindowButton(.miniaturizeButton)?.isHidden = true
            window.standardWindowButton(.zoomButton)?.isHidden = true
            
            // Render frameless transparency with drop shadow
            window.isOpaque = false
            window.backgroundColor = .clear
            window.hasShadow = true
        } else {
            // Normal Mode: standard OS window chrome
            window.titlebarAppearsTransparent = false
            window.titleVisibility = .visible
            window.title = "FocusBar"
            window.standardWindowButton(.closeButton)?.isHidden = false
            window.standardWindowButton(.miniaturizeButton)?.isHidden = false
            window.standardWindowButton(.zoomButton)?.isHidden = true
            
            // Standard opaque window background
            window.isOpaque = true
            window.backgroundColor = .windowBackgroundColor
        }
    }
}
