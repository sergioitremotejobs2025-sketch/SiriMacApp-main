import Foundation
import SwiftUI

// MARK: - Markdown Importer Demo

/// Demonstration of enhanced markdown import functionality
/// This file shows how the MarkdownImporter can handle the complex format
/// used in CODE_ARCHITECTURE_REFACTORING_TASKS.md
@MainActor
final class MarkdownImporterDemo: ObservableObject {
    
    // MARK: - Properties
    
    @Published var demoResults: String = ""
    @Published var isProcessing = false
    
    private let markdownImporter = MarkdownImporter()
    
    // MARK: - Demo Methods
    
    /// Demonstrates parsing the enhanced markdown format
    func demonstrateEnhancedParsing() async {
        isProcessing = true
        defer { isProcessing = false }
        
        // Sample markdown in the format used by CODE_ARCHITECTURE_REFACTORING_TASKS.md
        let sampleMarkdown = """
        # [ ] 3.2.5 Separate hotkey module
        - **Status**: ⏳ **IN PROGRESS**
        - **TDD Cycle**: Red-Green-Refactor ⏳
        - **Files to Move**: 
          - `HotkeyManager.swift` - Core hotkey management
          - `HotkeyConfiguration.swift` - Hotkey configuration
          - `HotkeyValidation.swift` - Hotkey validation
        
        ## [ ] 3.2.5.1 Extract hotkey manager
        - **Priority**: High
        - **Dependencies**: None
        
        ## [ ] 3.2.5.2 Extract hotkey configuration
        - **Priority**: Medium
        - **Dependencies**: HotkeyManager
        
        ## [ ] 3.2.5.3 Extract hotkey validation
        - **Priority**: Medium
        - **Dependencies**: HotkeyManager, HotkeyConfiguration
        
        # [x] 3.2.4 Separate configuration module ✅ **COMPLETED**
        - **Status**: ✅ Successfully separated and tested
        - **TDD Cycle**: Red-Green-Refactor ✅
        - **Files Moved to Module**: 
          - `ConfigurationModule.swift` - Core module implementation
          - `ConfigurationModuleInterface.swift` - Module interface protocol
        """
        
        do {
            // Parse the enhanced markdown
            let result = try await markdownImporter.parseEnhancedMarkdown(sampleMarkdown)
            
            // Generate demo results
            var results = "=== Enhanced Markdown Parsing Demo ===\n\n"
            
            results += "📋 PARSED TASKS:\n"
            for (index, task) in result.tasks.enumerated() {
                results += "\(index + 1). \(task.title)\n"
                results += "   Status: \(task.status ?? "None")\n"
                results += "   Completed: \(task.isCompleted ? "✅" : "⏳")\n"
                
                // Show metadata
                if !task.metadata.isEmpty {
                    results += "   Metadata:\n"
                    for (key, value) in task.metadata {
                        results += "     • \(key): \(value)\n"
                    }
                }
                results += "\n"
            }
            
            results += "📋 PARSED SUBTASKS:\n"
            for (index, subtask) in result.subtasks.enumerated() {
                results += "\(index + 1). \(subtask.title)\n"
                results += "   Status: \(subtask.status ?? "None")\n"
                results += "   Completed: \(subtask.isCompleted ? "✅" : "⏳")\n"
                
                // Show metadata
                if !subtask.metadata.isEmpty {
                    results += "   Metadata:\n"
                    for (key, value) in subtask.metadata {
                        results += "     • \(key): \(value)\n"
                    }
                }
                results += "\n"
            }
            
            results += "📋 PARSED NESTED SUBTASKS:\n"
            for (index, nestedSubtask) in result.nestedSubtasks.enumerated() {
                results += "\(index + 1). \(nestedSubtask.title)\n"
                results += "   Status: \(nestedSubtask.status ?? "None")\n"
                results += "   Completed: \(nestedSubtask.isCompleted ? "✅" : "⏳")\n"
                
                // Show metadata
                if !nestedSubtask.metadata.isEmpty {
                    results += "   Metadata:\n"
                    for (key, value) in nestedSubtask.metadata {
                        results += "     • \(key): \(value)\n"
                    }
                }
                results += "\n"
            }
            
            // Export back to markdown
            results += "📝 EXPORTED MARKDOWN:\n"
            results += "```markdown\n"
            results += markdownImporter.exportEnhancedMarkdown(result)
            results += "\n```\n"
            
            demoResults = results
            
        } catch {
            demoResults = "❌ Error parsing markdown: \(error.localizedDescription)"
        }
    }
    
    /// Demonstrates parsing the standard markdown format
    func demonstrateStandardParsing() async {
        isProcessing = true
        defer { isProcessing = false }
        
        let sampleMarkdown = """
        # [ ] Standard Task 1
        ## [x] Completed Subtask 1
        ### [ ] Nested Task 1
        # [x] Completed Task 2
        """
        
        do {
            let result = try markdownImporter.parseMarkdown(sampleMarkdown)
            
            var results = "=== Standard Markdown Parsing Demo ===\n\n"
            
            results += "📋 PARSED TASKS:\n"
            for (index, task) in result.tasks.enumerated() {
                results += "\(index + 1). \(task.title) - \(task.isCompleted ? "✅" : "⏳")\n"
            }
            
            results += "\n📋 PARSED SUBTASKS:\n"
            for (index, subtask) in result.subtasks.enumerated() {
                results += "\(index + 1). \(subtask.title) - \(subtask.isCompleted ? "✅" : "⏳")\n"
            }
            
            results += "\n📋 PARSED NESTED SUBTASKS:\n"
            for (index, nestedSubtask) in result.nestedSubtasks.enumerated() {
                results += "\(index + 1). \(nestedSubtask.title) - \(nestedSubtask.isCompleted ? "✅" : "⏳")\n"
            }
            
            demoResults = results
            
        } catch {
            demoResults = "❌ Error parsing markdown: \(error.localizedDescription)"
        }
    }
    
    /// Demonstrates parsing a real file
    func demonstrateRealFileParsing() async {
        isProcessing = true
        defer { isProcessing = false }
        
        // Try to read the actual CODE_ARCHITECTURE_REFACTORING_TASKS.md file
        let filePath = "docs/project/CODE_ARCHITECTURE_REFACTORING_TASKS.md"
        
        do {
            let fileURL = URL(fileURLWithPath: filePath)
            let markdownContent = try String(contentsOf: fileURL, encoding: .utf8)
            
            // Parse the real file
            let result = try await markdownImporter.parseEnhancedMarkdown(markdownContent)
            
            var results = "=== Real File Parsing Demo ===\n\n"
            results += "📁 File: \(filePath)\n"
            results += "📊 Statistics:\n"
            results += "   • Total Tasks: \(result.tasks.count)\n"
            results += "   • Total Subtasks: \(result.subtasks.count)\n"
            results += "   • Total Nested Subtasks: \(result.nestedSubtasks.count)\n\n"
            
            // Show first few tasks
            results += "📋 FIRST 5 TASKS:\n"
            for (index, task) in result.tasks.prefix(5).enumerated() {
                results += "\(index + 1). \(task.title)\n"
                results += "   Status: \(task.status ?? "None")\n"
                results += "   Completed: \(task.isCompleted ? "✅" : "⏳")\n\n"
            }
            
            // Show completion statistics
            let completedTasks = result.tasks.filter { $0.isCompleted }.count
            let completedSubtasks = result.subtasks.filter { $0.isCompleted }.count
            let completedNested = result.nestedSubtasks.filter { $0.isCompleted }.count
            
            results += "📈 COMPLETION STATISTICS:\n"
            results += "   • Tasks: \(completedTasks)/\(result.tasks.count) (\(String(format: "%.1f", Double(completedTasks) / Double(result.tasks.count) * 100))%)\n"
            results += "   • Subtasks: \(completedSubtasks)/\(result.subtasks.count) (\(String(format: "%.1f", Double(completedSubtasks) / Double(result.subtasks.count) * 100))%)\n"
            results += "   • Nested: \(completedNested)/\(result.nestedSubtasks.count) (\(String(format: "%.1f", Double(completedNested) / Double(result.nestedSubtasks.count) * 100))%)\n"
            
            demoResults = results
            
        } catch {
            demoResults = "❌ Error reading or parsing file: \(error.localizedDescription)"
        }
    }
}
