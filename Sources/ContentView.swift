import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = FocusTimerViewModel()
    
    @AppStorage("alwaysOnTop") private var alwaysOnTop = true
    @AppStorage("hudMode") private var hudMode = true
    @AppStorage("theme") private var theme = "system"
    @AppStorage("reduceMotion") private var reduceMotion = false
    
    @State private var showPreferences = false
    @FocusState private var isTitleFocused: Bool
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Main HUD Layout
            HStack(spacing: 10) {
                // If not in HUD mode, add spacer padding so controls clear standard macOS traffic lights
                if !hudMode {
                    Spacer()
                        .frame(width: 44)
                }
                
                // Visual Drag Handle
                Image(systemName: "line.3.horizontal")
                    .rotationEffect(.degrees(90))
                    .foregroundColor(colorScheme == .light ? Color.black.opacity(0.55) : Color.white.opacity(0.6))
                    .font(.system(size: 13, weight: .semibold))
                    .help("Drag anywhere on the background to move the window")
                
                // Editable Task Title Field (defaults to empty string)
                TextField(
                    "",
                    text: $viewModel.taskTitle,
                    prompt: Text("What needs your focus?")
                        .foregroundColor(colorScheme == .light ? Color.black.opacity(0.5) : Color.white.opacity(0.55))
                )
                .textFieldStyle(.plain)
                .font(.system(.body, design: .rounded))
                .foregroundColor(colorScheme == .light ? Color.black : Color.white)
                .focused($isTitleFocused)
                .onSubmit {
                    isTitleFocused = false
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color.primary.opacity(isTitleFocused ? 0.06 : 0.02))
                .cornerRadius(6)
                .help("Click to edit your task title")
                
                // Duration Preset Dropdown Menu
                Menu {
                    Button("15 minutes") { viewModel.setPreset(minutes: 15) }
                    Button("25 minutes") { viewModel.setPreset(minutes: 25) }
                    Button("50 minutes") { viewModel.setPreset(minutes: 50) }
                    Divider()
                    Button("Preferences...") { showPreferences = true }
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "timer")
                        Text(viewModel.activePresetLabel ?? "Preset")
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(colorScheme == .light ? Color.black.opacity(0.8) : Color.white.opacity(0.85))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Color.primary.opacity(0.04))
                    .cornerRadius(6)
                }
                .menuStyle(.borderlessButton)
                .frame(width: 90)
                .help("Select duration preset")
                
                // Monospaced Digit Countdown Timer
                Text(viewModel.timeString)
                    .font(.system(.title3, design: .monospaced))
                    .fontWeight(.bold)
                    .foregroundColor(viewModel.isRunning ? .orange : (colorScheme == .light ? Color.black : Color.white))
                    .frame(width: 55, alignment: .trailing)
                    .help("Time remaining")
                
                // Controls Group
                HStack(spacing: 6) {
                    // Start/Pause Toggle Button
                    Button(action: {
                        if viewModel.isRunning {
                            viewModel.pause()
                        } else {
                            viewModel.start()
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(viewModel.isRunning ? Color.orange : Color.green)
                                .frame(width: 28, height: 28)
                            
                            Image(systemName: viewModel.isRunning ? "pause.fill" : "play.fill")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.white)
                        }
                    }
                    .buttonStyle(PremiumButtonStyle(reduceMotion: reduceMotion))
                    .help(viewModel.isRunning ? "Pause session" : "Start session")
                    
                    // Reset Button
                    Button(action: {
                        viewModel.reset()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.primary.opacity(0.04))
                                .frame(width: 28, height: 28)
                            
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.7) : Color.white.opacity(0.75))
                        }
                    }
                    .buttonStyle(PremiumButtonStyle(reduceMotion: reduceMotion))
                    .help("Reset session")
                }
                
                // Preferences Gear Button
                Button(action: {
                    showPreferences = true
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.primary.opacity(0.02))
                            .frame(width: 28, height: 28)
                        Image(systemName: "gearshape")
                            .font(.system(size: 13))
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.7) : Color.white.opacity(0.75))
                    }
                }
                .buttonStyle(PremiumButtonStyle(reduceMotion: reduceMotion))
                .help("Preferences")
                
                // Frameless HUD Close/Quit Button (Only when HUD Mode is active)
                if hudMode {
                    Button(action: {
                        NSApplication.shared.terminate(nil)
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.primary.opacity(0.04))
                                .frame(width: 28, height: 28)
                            Image(systemName: "xmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.7) : Color.white.opacity(0.75))
                        }
                    }
                    .buttonStyle(PremiumButtonStyle(reduceMotion: reduceMotion))
                    .help("Quit FocusBar")
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 68)
            
            // Bottom Progress Bar (Subtle 2px height indicator)
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.primary.opacity(0.04))
                        .frame(height: 2)
                    
                    Rectangle()
                        .fill(viewModel.isRunning ? Color.orange : (viewModel.progress > 0 ? Color.primary.opacity(0.18) : Color.clear))
                        .frame(width: geometry.size.width * CGFloat(viewModel.progress), height: 2)
                        .animation(reduceMotion ? nil : .linear(duration: 1.0), value: viewModel.progress)
                }
            }
            .frame(height: 2)
        }
        .frame(minWidth: 480, maxWidth: .infinity, minHeight: 64, maxHeight: 120)
        .background(
            VisualEffectView(material: .hudWindow, blendingMode: .withinWindow)
                .clipShape(RoundedRectangle(cornerRadius: hudMode ? 16 : 0))
        )
        .modifier(GlowModifier(isRunning: viewModel.isRunning, reduceMotion: reduceMotion))
        .preferredColorScheme(theme == "light" ? .light : (theme == "dark" ? .dark : nil))
        .sheet(isPresented: $showPreferences) {
            PreferencesView(viewModel: viewModel)
        }
        .background(
            WindowAccessor(alwaysOnTop: alwaysOnTop, hudMode: hudMode)
        )
    }
}
