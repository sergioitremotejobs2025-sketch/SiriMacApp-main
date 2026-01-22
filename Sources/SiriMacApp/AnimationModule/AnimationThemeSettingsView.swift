// Project 3 Task 3.0.4: Animation System Theming and Customization
// This file provides the settings UI for animation theming and customization.

import SwiftUI

struct AnimationThemeSettingsView: View {
    @StateObject private var themeManager = AnimationThemeManager()
    
    var body: some View {
        Form {
            Section(header: Text("Animation Theme")) {
                Picker("Theme", selection: $themeManager.selectedTheme) {
                    ForEach(themeManager.availableThemes) { theme in
                        VStack(alignment: .leading) {
                            Text(theme.name).bold()
                            Text(theme.description).font(.caption).foregroundColor(.secondary)
                        }
                        .tag(theme)
                    }
                }
                .pickerStyle(.inline)
            }
            
            Section(header: Text("Theme Details")) {
                Text("Curve: \(themeManager.selectedTheme.curve.rawValue.capitalized)")
                Text("Duration: \(String(format: "%.2fs", themeManager.selectedTheme.duration))")
                if themeManager.selectedTheme.reducedMotion {
                    Label("Reduced Motion Compatible", systemImage: "figure.walk")
                        .foregroundColor(.green)
                }
                if themeManager.selectedTheme.highContrast {
                    Label("High Contrast Compatible", systemImage: "eye")
                        .foregroundColor(.yellow)
                }
                if themeManager.selectedTheme.accessibilityAware {
                    Label("Accessibility Aware", systemImage: "person.crop.circle.badge.checkmark")
                        .foregroundColor(.blue)
                }
            }
        }
        .navigationTitle("Animation Theme")
        // .navigationBarTitleDisplayMode(.inline) // Not available on macOS
    }
}

struct AnimationThemeSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        AnimationThemeSettingsView()
    }
} 