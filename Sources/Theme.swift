import SwiftUI

struct Theme {
    static let cornerRadius: CGFloat = 16
    static let barHeight: CGFloat = 80
    
    // Sleek gradient for the active timer state
    static var activeGradient: LinearGradient {
        LinearGradient(
            colors: [Color.orange, Color.red],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // Calm gradient for paused/idle timer state
    static var idleGradient: LinearGradient {
        LinearGradient(
            colors: [Color.blue, Color.teal],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// Custom modern button style with hover & press animations, respects Reduce Motion
struct PremiumButtonStyle: ButtonStyle {
    var isAccent: Bool = false
    var reduceMotion: Bool = false
    
    @State private var isHovered = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(reduceMotion ? 1.0 : (configuration.isPressed ? 0.95 : (isHovered ? 1.05 : 1.0)))
            .animation(reduceMotion ? nil : .spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
            .animation(reduceMotion ? nil : .spring(response: 0.2, dampingFraction: 0.6), value: isHovered)
            .onHover { hovering in
                isHovered = hovering
            }
    }
}

// Pulse animation modifier for the active timer state
struct GlowModifier: ViewModifier {
    var isRunning: Bool
    var reduceMotion: Bool
    @State private var animateGlow = false
    
    func body(content: Content) -> some View {
        content
            .shadow(
                color: isRunning ? Color.orange.opacity(0.4) : Color.blue.opacity(0.15),
                radius: isRunning ? (animateGlow ? 8 : 4) : 2,
                x: 0,
                y: 1
            )
            .onAppear {
                if !reduceMotion && isRunning {
                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                        animateGlow = true
                    }
                }
            }
            .onChange(of: isRunning) { running in
                if reduceMotion { return }
                if running {
                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                        animateGlow = true
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        animateGlow = false
                    }
                }
            }
    }
}

// Background VisualEffect (vibrancy/blur) view wrapper
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
