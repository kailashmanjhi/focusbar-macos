import SwiftUI

struct PreferencesView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: FocusTimerViewModel
    
    @AppStorage("alwaysOnTop") private var alwaysOnTop = true
    @AppStorage("hudMode") private var hudMode = true
    @AppStorage("theme") private var theme = "system"
    @AppStorage("reduceMotion") private var reduceMotion = false
    
    @State private var customMinutesString: String = ""
    @State private var validationError: String? = nil
    @FocusState private var isFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack(spacing: 10) {
                Image(systemName: "slider.horizontal.3")
                    .font(.title2)
                    .foregroundColor(.accentColor)
                Text("FocusBar Preferences")
                    .font(.headline)
                Spacer()
            }
            
            Divider().opacity(0.4)
            
            // Content Sections
            VStack(alignment: .leading, spacing: 16) {
                // Section 1: Timer Settings
                VStack(alignment: .leading, spacing: 6) {
                    Text("Timer Settings")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 12) {
                        Text("Duration:")
                            .foregroundColor(.secondary)
                        
                        TextField("Minutes", text: $customMinutesString, onCommit: {
                            validateAndApply()
                        })
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                        .multilineTextAlignment(.center)
                        .focused($isFieldFocused)
                        .help("Enter duration in minutes")
                        
                        Text("minutes")
                            .foregroundColor(.secondary)
                    }
                    
                    if let error = validationError {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                Divider().opacity(0.3)
                
                // Section 2: Window
                VStack(alignment: .leading, spacing: 8) {
                    Text("Window")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle("Always on Top (Floating HUD)", isOn: $alwaysOnTop)
                            .toggleStyle(.checkbox)
                        
                        Toggle("HUD Mode (Frameless, hides OS title bar)", isOn: $hudMode)
                            .toggleStyle(.checkbox)
                        
                        Toggle("Reduce Motion (Fades instead of scales)", isOn: $reduceMotion)
                            .toggleStyle(.checkbox)
                    }
                }
                
                Divider().opacity(0.3)
                
                // Section 3: Appearance
                VStack(alignment: .leading, spacing: 6) {
                    Text("Appearance")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Picker("Theme Selection", selection: $theme) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
                
                Divider().opacity(0.3)
                
                // Section 4: Notifications
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notifications")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    HStack {
                        Button(action: {
                            viewModel.playAlertSound()
                        }) {
                            Label("Test Sound", systemImage: "speaker.wave.2")
                        }
                        .buttonStyle(.bordered)
                        
                        Spacer()
                        
                        Button(action: {
                            viewModel.requestNotificationPermission()
                        }) {
                            Label("Request Alerts", systemImage: "bell.badge")
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            
            Spacer(minLength: 8)
            
            // Footer
            HStack {
                Spacer()
                Button("Done") {
                    // Try to validate and apply current changes before closing
                    validateAndApply()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.bordered) // Made visually secondary (not prominent)
            }
        }
        .padding(24)
        .frame(width: 360, height: 480)
        .onAppear {
            revertToCurrent()
        }
        .onChange(of: viewModel.duration) { newDuration in
            customMinutesString = String(Int(newDuration / 60))
        }
        .onChange(of: isFieldFocused) { focused in
            if !focused {
                validateAndApply()
            }
        }
    }
    
    private func validateAndApply() {
        if customMinutesString.isEmpty {
            revertToCurrent()
            return
        }
        
        if let mins = Double(customMinutesString), mins >= 1, mins <= 180 {
            viewModel.updateCustomDuration(minutes: mins)
            validationError = nil
        } else {
            validationError = "Must be between 1 and 180 minutes."
            revertToCurrent()
            
            // Clear error after a short delay so it doesn't stay indefinitely
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                validationError = nil
            }
        }
    }
    
    private func revertToCurrent() {
        customMinutesString = String(Int(viewModel.duration / 60))
    }
}
