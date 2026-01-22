import SwiftUI

struct MenuCustomizationSettingsView: View {
    @StateObject private var menuCustomizationManager: MenuCustomizationManager
    @State private var showingReorderSheet = false
    
    init(appSettings: AppSettings) {
        self._menuCustomizationManager = StateObject(wrappedValue: MenuCustomizationManager(appSettings: appSettings))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // MARK: - Menu Size Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Menu Size")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("MenuSizeHeader")
                    
                    Picker("Menu Size", selection: $menuCustomizationManager.currentMenuSize) {
                        ForEach(MenuSize.allCases, id: \.self) { size in
                            Text(size.displayName)
                                .tag(size)
                                .accessibilityLabel(size.displayName)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .onChange(of: menuCustomizationManager.currentMenuSize) { _ in
                        menuCustomizationManager.setMenuSize(menuCustomizationManager.currentMenuSize)
                    }
                    .accessibilityLabel("Menu Size Picker")
                    .accessibilityHint("Choose the size of the floating menu")
                    .accessibilityIdentifier("MenuSizePicker")
                    
                    Text("Choose the size of the floating menu")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityHidden(true)
                }
                .padding()
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
                
                // MARK: - Menu Theme Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Menu Theme")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("MenuThemeHeader")
                    
                    Picker("Menu Theme", selection: $menuCustomizationManager.currentTheme) {
                        ForEach(MenuTheme.allCases, id: \.self) { theme in
                            Text(theme.displayName)
                                .tag(theme)
                                .accessibilityLabel(theme.displayName)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .onChange(of: menuCustomizationManager.currentTheme) { _ in
                        menuCustomizationManager.setMenuTheme(menuCustomizationManager.currentTheme)
                    }
                    .accessibilityLabel("Menu Theme Picker")
                    .accessibilityHint("Choose the visual theme for the menu")
                    .accessibilityIdentifier("MenuThemePicker")
                    
                    Text("Choose the visual theme for the menu")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityHidden(true)
                }
                .padding()
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
                
                // MARK: - Menu Item Visibility Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Menu Items")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("MenuItemsHeader")
                        
                        Spacer()
                        
                        Button("Reorder") {
                            showingReorderSheet = true
                        }
                        .buttonStyle(.bordered)
                        .accessibilityLabel("Reorder Menu Items")
                        .accessibilityHint("Open menu item reordering sheet")
                        .accessibilityIdentifier("ReorderButton")
                    }
                    
                    VStack(spacing: 8) {
                        ForEach(CustomMenuItem.allCases, id: \.self) { item in
                            HStack {
                                Image(systemName: item.iconName)
                                    .foregroundColor(.accentColor)
                                    .frame(width: 20)
                                    .accessibilityHidden(true)
                                
                                Text(item.displayName)
                                    .foregroundColor(.primary)
                                    .accessibilityLabel(item.displayName)
                                    .accessibilityIdentifier("MenuItemLabel_\(item.rawValue)")
                                
                                Spacer()
                                
                                Toggle("", isOn: Binding(
                                    get: { menuCustomizationManager.isMenuItemVisible(item) },
                                    set: { _ in menuCustomizationManager.toggleMenuItemVisibility(item) }
                                ))
                                .labelsHidden()
                                .accessibilityLabel("Toggle \(item.displayName) visibility")
                                .accessibilityIdentifier("MenuItemToggle_\(item.rawValue)")
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    
                    Text("Toggle visibility of menu items")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityHidden(true)
                }
                .padding()
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
                
                // MARK: - Reset Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Reset to Defaults")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("ResetHeader")
                    
                    Button("Reset All Menu Customizations") {
                        menuCustomizationManager.resetToDefaults()
                    }
                    .buttonStyle(.borderedProminent)
                    .foregroundColor(.red)
                    .accessibilityLabel("Reset All Menu Customizations")
                    .accessibilityHint("Restore all menu settings to their default values")
                    .accessibilityIdentifier("ResetButton")
                    
                    Text("Restore all menu settings to their default values")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityHidden(true)
                }
                .padding()
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
            }
            .padding()
        }
        .navigationTitle("Menu Customization")
        .accessibilityIdentifier("MenuCustomizationSettingsView")
        .sheet(isPresented: $showingReorderSheet) {
            MenuItemReorderView(menuCustomizationManager: menuCustomizationManager)
        }
    }
}

// MARK: - Menu Item Reorder View
struct MenuItemReorderView: View {
    @ObservedObject var menuCustomizationManager: MenuCustomizationManager
    @Environment(\.dismiss) private var dismiss
    @State private var reorderedItems: [CustomMenuItem]
    
    init(menuCustomizationManager: MenuCustomizationManager) {
        self.menuCustomizationManager = menuCustomizationManager
        self._reorderedItems = State(initialValue: menuCustomizationManager.getMenuItemOrder())
    }
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Drag to reorder menu items")
                    .font(.headline)
                    .padding()
                    .accessibilityLabel("Drag to reorder menu items")
                    .accessibilityIdentifier("ReorderHeader")
                
                List {
                    ForEach(reorderedItems, id: \.self) { item in
                        HStack {
                            Image(systemName: item.iconName)
                                .foregroundColor(.accentColor)
                                .frame(width: 20)
                                .accessibilityHidden(true)
                            
                            Text(item.displayName)
                                .foregroundColor(.primary)
                                .accessibilityLabel(item.displayName)
                                .accessibilityIdentifier("ReorderItemLabel_\(item.rawValue)")
                            
                            Spacer()
                            
                            Image(systemName: "line.3.horizontal")
                                .foregroundColor(.secondary)
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, 4)
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("ReorderRow_\(item.rawValue)")
                    }
                    .onMove { from, to in
                        reorderedItems.move(fromOffsets: from, toOffset: to)
                    }
                }
                .listStyle(PlainListStyle())
                .accessibilityLabel("Reorder Menu Items List")
                .accessibilityIdentifier("ReorderList")
            }
            .navigationTitle("Reorder Menu Items")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .accessibilityLabel("Cancel Reordering")
                    .accessibilityIdentifier("ReorderCancelButton")
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        // Update the menu item order
                        menuCustomizationManager.menuItemOrder = reorderedItems
                        menuCustomizationManager.saveSettings()
                        dismiss()
                    }
                    .accessibilityLabel("Save Reordered Menu Items")
                    .accessibilityIdentifier("ReorderSaveButton")
                }
            }
        }
        .accessibilityIdentifier("MenuItemReorderView")
    }
}

// MARK: - Supporting Extensions
extension MenuSize {
    var displayName: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        }
    }
}

extension MenuTheme {
    var displayName: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .auto: return "Auto"
        }
    }
}

extension CustomMenuItem {
    var displayName: String {
        switch self {
        case .aiChat: return "AI Chat"
        case .textSummarization: return "Text Summarization"
        case .projectManagement: return "Project Management"
        case .settings: return "Settings"
        }
    }
    
    var iconName: String {
        switch self {
        case .aiChat: return "message.fill"
        case .textSummarization: return "doc.text.fill"
        case .projectManagement: return "folder.fill"
        case .settings: return "gear"
        }
    }
}

// MARK: - Preview
struct MenuCustomizationSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        MenuCustomizationSettingsView(appSettings: AppSettings())
    }
} 