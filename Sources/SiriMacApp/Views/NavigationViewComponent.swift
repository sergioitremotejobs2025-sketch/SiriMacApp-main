import SwiftUI

/// NavigationViewComponent - Extracted from ContentView.swift
/// This component handles the main navigation structure including:
/// - TabView with all main application tabs
/// - Font scaling support
/// - Accessibility compliance
/// - All tab items with proper labels and icons
struct NavigationViewComponent: View {
    
    // MARK: - Properties
    
    let userFontSizeScale: CGFloat
    
    // MARK: - Initialization
    
    init(userFontSizeScale: CGFloat) {
        self.userFontSizeScale = userFontSizeScale
    }
    
    // MARK: - Body
    
    var body: some View {
        TabView {
            // Tasks Tab
            TaskListViewComponent()
                .environment(\.userFontSizeScale, userFontSizeScale)
                .tabItem {
                    Label("Activities", systemImage: "checkmark.circle")
                }
                .accessibilityIdentifier("Activities")
            
            // Projects Tab
            ProjectsView()
                .tabItem {
                    Label("Projects", systemImage: "folder")
                }
                .accessibilityIdentifier("Projects")
            
            // Notes Tab
            NoteView()
                .tabItem {
                    Label("Notes", systemImage: "note.text")
                }
                .accessibilityIdentifier("Notes")
            
            // AI Assistant Tab
            AIView()
                .tabItem {
                    Label("AI Assistant", systemImage: "brain.head.profile")
                }
                .accessibilityIdentifier("AI Functions")
            
            // Text Summarization Tab
            TextSummarizationView()
                .tabItem {
                    Label("Text Summarization", systemImage: "text.quote")
                }
                .accessibilityIdentifier("Text Summarization")
            
            // ChatGPT Tab
            ChatGPTChatView()
                .tabItem {
                    Label("ChatGPT", systemImage: "bubble.left.and.bubble.right.fill")
                }
                .accessibilityIdentifier("ChatGPT")
            
            // Import/Export Tab
            ImprovedImportExportView()
                .environment(\.userFontSizeScale, userFontSizeScale)
                .tabItem {
                    Label("Import/Export", systemImage: "doc.text.magnifyingglass")
                }
                .accessibilityIdentifier("ImprovedImportExport")
            
            // Cursor IDE Control Tab (Phase 10)
            CursorControlTabView()
                .environment(\.userFontSizeScale, userFontSizeScale)
                .tabItem {
                    Label("Cursor IDE", systemImage: "cursorarrow.click.2")
                }
                .accessibilityIdentifier("CursorIDE")
            
            // MCP Settings Tab
            MCPSettingsView()
                .environment(\.userFontSizeScale, userFontSizeScale)
                .tabItem {
                    Label("MCP Settings", systemImage: "network")
                }
                .accessibilityIdentifier("MCPSettings")
        }
        .frame(minWidth: 600, minHeight: 400)
        .padding()
    }
}

// MARK: - Preview

#Preview {
    NavigationViewComponent(userFontSizeScale: 1.0)
}
