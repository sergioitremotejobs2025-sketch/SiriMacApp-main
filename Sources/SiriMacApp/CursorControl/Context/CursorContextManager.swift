import Foundation
import AppKit
import ApplicationServices

/// Structure representing the current context in Cursor
public struct CursorContext {
    /// The current file path if a file is open
    public let currentFile: String?
    
    /// The workspace/project root directory
    public let workspacePath: String?
    
    /// The directory of the current file
    public let currentFileDirectory: String?
    
    /// Timestamp when this context was captured
    public let timestamp: Date
    
    public init(
        currentFile: String? = nil,
        workspacePath: String? = nil,
        currentFileDirectory: String? = nil,
        timestamp: Date = Date()
    ) {
        self.currentFile = currentFile
        self.workspacePath = workspacePath
        self.currentFileDirectory = currentFileDirectory
        self.timestamp = timestamp
    }
}

/// Manager for tracking Cursor context (current file, workspace, etc.)
@MainActor
public final class CursorContextManager {
    
    // MARK: - Singleton
    
    public static let shared = CursorContextManager()
    
    // MARK: - Properties
    
    @Published private(set) var context: CursorContext?
    
    private let accessibilityController: CursorAccessibilityController
    private let workspace = NSWorkspace.shared
    private var contextCache: CursorContext?
    private var cacheTimestamp: Date?
    private let cacheTimeout: TimeInterval = 2.0 // Cache context for 2 seconds
    
    // Common workspace root markers
    private let workspaceRootMarkers = [
        ".git",
        ".svn",
        "package.json",
        "Cargo.toml",
        "go.mod",
        "pyproject.toml",
        "requirements.txt",
        "Pipfile",
        "Gemfile",
        "Podfile",
        "pubspec.yaml",
        "composer.json",
        ".project", // Eclipse
        "project.clj", // Leiningen
        "Makefile",
        "CMakeLists.txt",
        ".vscode", // VS Code/Cursor workspace settings
        "workspace.code-workspace"
    ]
    
    // MARK: - Initialization
    
    private init() {
        self.accessibilityController = CursorAccessibilityController()
    }
    
    // MARK: - Current File Detection
    
    /// Gets the currently open file path in Cursor
    /// - Returns: The file path if detected, nil otherwise
    public func getCurrentFile() async -> String? {
        // Check if Cursor is running
        guard await CursorManager.shared.isCursorRunning() else {
            return nil
        }
        
        // Check permissions
        guard accessibilityController.hasAccessibilityPermission() else {
            return nil
        }
        
        do {
            // Get all Cursor windows
            let windows = try await accessibilityController.getCursorWindows()
            
            // Find the frontmost window
            guard let frontmostWindow = windows.first(where: { window in
                // Check if window is frontmost/active
                var isMainRef: CFTypeRef?
                let result = AXUIElementCopyAttributeValue(
                    window,
                    kAXMainAttribute as CFString,
                    &isMainRef
                )
                
                if result == .success, let isMainRef = isMainRef {
                    // Check if it's a CFBoolean
                    if CFGetTypeID(isMainRef) == CFBooleanGetTypeID(),
                       CFBooleanGetValue(isMainRef as! CFBoolean) {
                        return true
                    }
                }
                
                // Fallback: check if window is focused
                var isFocusedRef: CFTypeRef?
                let focusedResult = AXUIElementCopyAttributeValue(
                    window,
                    kAXFocusedAttribute as CFString,
                    &isFocusedRef
                )
                
                if focusedResult == .success, let isFocusedRef = isFocusedRef {
                    // Check if it's a CFBoolean
                    if CFGetTypeID(isFocusedRef) == CFBooleanGetTypeID(),
                       CFBooleanGetValue(isFocusedRef as! CFBoolean) {
                        return true
                    }
                }
                
                return false
            }) ?? windows.first else {
                return nil
            }
            
            // Try to get document/file path from window
            // Cursor/VS Code windows typically have a title with the file path
            var titleRef: CFTypeRef?
            let titleResult = AXUIElementCopyAttributeValue(
                frontmostWindow,
                kAXTitleAttribute as CFString,
                &titleRef
            )
            
            if titleResult == .success, let title = titleRef as? String {
                // Extract file path from title
                // Format might be: "file.swift - ProjectName" or just "file.swift"
                let filePath = extractFilePathFromTitle(title)
                if let path = filePath, FileManager.default.fileExists(atPath: path) {
                    return path
                }
                
                // Try to get document attribute (some applications support this)
                var documentRef: CFTypeRef?
                let documentResult = AXUIElementCopyAttributeValue(
                    frontmostWindow,
                    kAXDocumentAttribute as CFString,
                    &documentRef
                )
                
                if documentResult == .success, let documentURL = documentRef as? String {
                    if FileManager.default.fileExists(atPath: documentURL) {
                        return documentURL
                    }
                }
            }
            
            // Alternative: Try to get file path from focused text area
            if let textArea = try? await accessibilityController.findUIElement(
                byRole: kAXTextAreaRole as String,
                inWindow: frontmostWindow
            ) {
                // Text areas in some apps have document attributes
                var documentRef: CFTypeRef?
                let documentResult = AXUIElementCopyAttributeValue(
                    textArea,
                    kAXDocumentAttribute as CFString,
                    &documentRef
                )
                
                if documentResult == .success, let documentURL = documentRef as? String {
                    if FileManager.default.fileExists(atPath: documentURL) {
                        return documentURL
                    }
                }
            }
            
        } catch {
            // If accessibility access fails, return nil
            return nil
        }
        
        return nil
    }
    
    // MARK: - Workspace Detection
    
    /// Gets the current workspace/project root directory
    /// - Returns: The workspace path if detected, nil otherwise
    public func getWorkspacePath() async -> String? {
        // First try to get from current file
        if let currentFile = await getCurrentFile() {
            if let workspaceRoot = detectWorkspaceRoot(from: currentFile) {
                return workspaceRoot
            }
        }
        
        // Alternative: Check window title for workspace info
        // Cursor/VS Code windows may contain workspace path in title
        
        return nil
    }
    
    /// Detects workspace root from a file path by looking for common markers
    /// - Parameter filePath: The file path to start from
    /// - Returns: The workspace root directory, or nil if not found
    public func detectWorkspaceRoot(from filePath: String) -> String? {
        var currentPath = (filePath as NSString).deletingLastPathComponent
        
        // Walk up the directory tree looking for workspace markers
        let fileManager = FileManager.default
        var maxDepth = 10 // Prevent infinite loops
        
        while maxDepth > 0 && !currentPath.isEmpty && currentPath != "/" {
            // Check for workspace markers
            for marker in workspaceRootMarkers {
                let markerPath = (currentPath as NSString).appendingPathComponent(marker)
                if fileManager.fileExists(atPath: markerPath) {
                    return currentPath
                }
            }
            
            // Move up one directory
            let parentPath = (currentPath as NSString).deletingLastPathComponent
            if parentPath == currentPath {
                break // Reached root
            }
            currentPath = parentPath
            maxDepth -= 1
        }
        
        // Fallback: return the directory containing the file if no workspace found
        return (filePath as NSString).deletingLastPathComponent
    }
    
    // MARK: - Relative Path Resolution
    
    /// Resolves a relative path to an absolute path
    /// - Parameters:
    ///   - relativePath: The relative path to resolve
    ///   - basePath: Optional base path. If nil, uses current file directory or workspace
    /// - Returns: The resolved absolute path
    public func resolveRelativePath(_ relativePath: String, relativeTo basePath: String? = nil) async -> String? {
        // If path is already absolute, return as-is
        if (relativePath as NSString).isAbsolutePath {
            return relativePath
        }
        
        // Determine base path
        let base: String?
        if let basePath = basePath {
            base = basePath
        } else {
            // Try current file directory first
            if let currentFile = await getCurrentFile() {
                base = (currentFile as NSString).deletingLastPathComponent
            } else {
                // Fallback to workspace path
                base = await getWorkspacePath()
            }
        }
        
        guard let base = base else {
            return nil
        }
        
        // Resolve relative path
        let resolvedPath = (base as NSString).appendingPathComponent(relativePath)
        let standardizedPath = (resolvedPath as NSString).standardizingPath
        
        // Expand tilde if present
        let expandedPath = (standardizedPath as NSString).expandingTildeInPath
        
        return expandedPath
    }
    
    /// Resolves a file name to a full path within the workspace
    /// - Parameter fileName: The file name to resolve
    /// - Returns: The full path if found, nil otherwise
    public func resolveFileName(_ fileName: String) async -> String? {
        guard let workspacePath = await getWorkspacePath() else {
            return nil
        }
        
        // First try exact match in workspace root
        let rootPath = (workspacePath as NSString).appendingPathComponent(fileName)
        if FileManager.default.fileExists(atPath: rootPath) {
            return rootPath
        }
        
        // Search recursively in workspace (with reasonable depth limit)
        if let foundPath = searchForFile(fileName, in: workspacePath, maxDepth: 3) {
            return foundPath
        }
        
        return nil
    }
    
    // MARK: - Context Management
    
    /// Gets the current context (cached if recent)
    /// - Returns: The current CursorContext
    public func getContext() async -> CursorContext {
        // Check cache
        if let cached = contextCache,
           let timestamp = cacheTimestamp,
           Date().timeIntervalSince(timestamp) < cacheTimeout {
            return cached
        }
        
        // Refresh context
        return await updateContext()
    }
    
    /// Updates and returns the current context
    /// - Returns: The updated CursorContext
    public func updateContext() async -> CursorContext {
        let currentFile = await getCurrentFile()
        let workspacePath = await getWorkspacePath()
        let currentFileDirectory = currentFile.map { ($0 as NSString).deletingLastPathComponent }
        
        let newContext = CursorContext(
            currentFile: currentFile,
            workspacePath: workspacePath,
            currentFileDirectory: currentFileDirectory,
            timestamp: Date()
        )
        
        contextCache = newContext
        cacheTimestamp = Date()
        context = newContext
        
        return newContext
    }
    
    // MARK: - Private Helpers
    
    /// Extracts file path from window title
    /// - Parameter title: The window title string
    /// - Returns: The file path if found, nil otherwise
    private func extractFilePathFromTitle(_ title: String) -> String? {
        // Window title formats:
        // - "file.swift - ProjectName"
        // - "file.swift"
        // - "/path/to/file.swift"
        
        // Try to extract path if it starts with /
        if title.hasPrefix("/") {
            let components = title.components(separatedBy: " - ")
            if let path = components.first {
                return path.trimmingCharacters(in: .whitespaces)
            }
        }
        
        // If title contains a file extension, might be a filename
        // But we can't resolve it without workspace context
        return nil
    }
    
    /// Recursively searches for a file in a directory
    /// - Parameters:
    ///   - fileName: The file name to search for
    ///   - directory: The directory to search in
    ///   - maxDepth: Maximum search depth
    /// - Returns: The full path if found, nil otherwise
    private func searchForFile(_ fileName: String, in directory: String, maxDepth: Int) -> String? {
        guard maxDepth > 0 else { return nil }
        
        let fileManager = FileManager.default
        
        guard let contents = try? fileManager.contentsOfDirectory(atPath: directory) else {
            return nil
        }
        
        // Check current directory first
        for item in contents {
            if item == fileName {
                let fullPath = (directory as NSString).appendingPathComponent(item)
                if fileManager.fileExists(atPath: fullPath) {
                    var isDirectory: ObjCBool = false
                    fileManager.fileExists(atPath: fullPath, isDirectory: &isDirectory)
                    if !isDirectory.boolValue {
                        return fullPath
                    }
                }
            }
        }
        
        // Recursively search subdirectories
        for item in contents {
            let itemPath = (directory as NSString).appendingPathComponent(item)
            
            var isDirectory: ObjCBool = false
            guard fileManager.fileExists(atPath: itemPath, isDirectory: &isDirectory),
                  isDirectory.boolValue else {
                continue
            }
            
            // Skip common ignored directories
            let ignoredDirectories = ["node_modules", ".git", "build", "dist", ".vscode", ".idea"]
            if ignoredDirectories.contains(item) {
                continue
            }
            
            if let found = searchForFile(fileName, in: itemPath, maxDepth: maxDepth - 1) {
                return found
            }
        }
        
        return nil
    }
}

