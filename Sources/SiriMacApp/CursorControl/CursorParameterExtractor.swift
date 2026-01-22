import Foundation

/// Structure to hold all extracted parameters from voice input
public struct ExtractedCursorParameters {
    public let filePath: String?
    public let lineNumber: Int?
    public let text: String?
    public let searchText: String?
    public let replaceText: String?
    public let commandName: String?
    public let directoryPath: String?
    public let fileName: String?
    public let tabIdentifier: String?
    
    public init(
        filePath: String? = nil,
        lineNumber: Int? = nil,
        text: String? = nil,
        searchText: String? = nil,
        replaceText: String? = nil,
        commandName: String? = nil,
        directoryPath: String? = nil,
        fileName: String? = nil,
        tabIdentifier: String? = nil
    ) {
        self.filePath = filePath
        self.lineNumber = lineNumber
        self.text = text
        self.searchText = searchText
        self.replaceText = replaceText
        self.commandName = commandName
        self.directoryPath = directoryPath
        self.fileName = fileName
        self.tabIdentifier = tabIdentifier
    }
}

/// Utility for extracting parameters from natural language voice commands for Cursor operations
public final class CursorParameterExtractor {
    
    public init() {}
    
    // MARK: - File Path Extraction
    
    /// Extracts a file path from the input string
    /// - Parameter input: The natural language input
    /// - Returns: The extracted file path, or nil if not found
    public func extractFilePath(from input: String) -> String? {
        // Patterns for file paths
        let patterns = [
            // Absolute paths
            #"/(?:[^/\s]+/)*[^/\s]+\.\w+"#,  // /path/to/file.ext
            #"~/(?:[^/\s]+/)*[^/\s]+\.\w+"#, // ~/path/to/file.ext
            // Relative paths
            #"\./(?:[^/\s]+/)*[^/\s]+\.\w+"#, // ./path/to/file.ext
            // Paths with spaces (in quotes)
            #"['"]/(?:[^'"/\n]+/)*[^'"/\n]+\.\w+['"]"#,
            #"['"]~/(?:[^'"/\n]+/)*[^'"/\n]+\.\w+['"]"#,
            #"['"]\./(?:[^'"/\n]+/)*[^'"/\n]+\.\w+['"]"#
        ]
        
        for pattern in patterns {
            if let range = input.range(of: pattern, options: .regularExpression) {
                var path = String(input[range])
                // Remove quotes if present
                path = path.trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
                return path
            }
        }
        
        // Try to find path after keywords
        let keywords = ["open file", "file", "at", "in", "into"]
        for keyword in keywords {
            if let keywordRange = input.range(of: keyword, options: .caseInsensitive) {
                let afterKeyword = String(input[keywordRange.upperBound...])
                let trimmed = afterKeyword.trimmingCharacters(in: .whitespaces)
                
                // Try to extract path from text after keyword
                for pattern in patterns {
                    if let range = trimmed.range(of: pattern, options: .regularExpression) {
                        var path = String(trimmed[range])
                        path = path.trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
                        return path
                    }
                }
                
                // Try to extract simple file name
                let words = trimmed.components(separatedBy: .whitespaces)
                if let firstWord = words.first, firstWord.contains(".") {
                    return firstWord
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Line Number Extraction
    
    /// Extracts a line number from the input string
    /// - Parameter input: The natural language input
    /// - Returns: The extracted line number, or nil if not found
    public func extractLineNumber(from input: String) -> Int? {
        // Pattern to match line number after "line" keyword
        let patterns = [
            #"line\s+(\d+)"#,
            #"line\s+number\s+(\d+)"#,
            #"at\s+line\s+(\d+)"#,
            #"\bline\s+(\d+)\b"#
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                let range = NSRange(input.startIndex..., in: input)
                if let match = regex.firstMatch(in: input, options: [], range: range),
                   match.numberOfRanges > 1 {
                    let lineRange = Range(match.range(at: 1), in: input)!
                    let lineString = String(input[lineRange])
                    if let lineNumber = Int(lineString), lineNumber > 0 {
                        return lineNumber
                    }
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Text Content Extraction
    
    /// Extracts text content from the input string
    /// - Parameter input: The natural language input
    /// - Returns: The extracted text content, or nil if not found
    public func extractTextContent(from input: String) -> String? {
        // Try to extract quoted text first
        let quotedPattern = #"["']([^"']+)["']"#
        if let regex = try? NSRegularExpression(pattern: quotedPattern, options: []) {
            let range = NSRange(input.startIndex..., in: input)
            if let match = regex.firstMatch(in: input, options: [], range: range),
               match.numberOfRanges > 1 {
                let textRange = Range(match.range(at: 1), in: input)!
                return String(input[textRange])
            }
        }
        
        // Extract text after keywords like "insert text", "text", "add text"
        let keywords = ["insert text", "text", "add text", "type text"]
        for keyword in keywords {
            if let keywordRange = input.range(of: keyword, options: .caseInsensitive) {
                let afterKeyword = String(input[keywordRange.upperBound...])
                    .trimmingCharacters(in: .whitespaces)
                
                // Stop at keywords that indicate the end of text
                let stopKeywords = ["into", "in", "at", "file", "line", "and"]
                var text = afterKeyword
                for stopKeyword in stopKeywords {
                    if let stopRange = text.range(of: stopKeyword, options: .caseInsensitive) {
                        text = String(text[..<stopRange.lowerBound])
                            .trimmingCharacters(in: .whitespaces)
                        break
                    }
                }
                
                if !text.isEmpty {
                    return text
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Replace Text Extraction
    
    /// Structure to hold search and replace text
    public struct ReplaceTextPair {
        public let searchText: String
        public let replaceText: String
    }
    
    /// Extracts search and replace text from the input string
    /// - Parameter input: The natural language input
    /// - Returns: A tuple with search and replace text, or nil if not found
    public func extractReplaceTexts(from input: String) -> ReplaceTextPair? {
        // Patterns for replace commands
        let patterns = [
            ("replace", "with"),
            ("find and replace", "with"),
            ("replace", "by"),
            ("find", "replace with")
        ]
        
        for (searchKeyword, replaceKeyword) in patterns {
            if let searchRange = input.range(of: searchKeyword, options: .caseInsensitive),
               let replaceRange = input.range(of: replaceKeyword, options: .caseInsensitive) {
                
                // Extract text between keywords
                let searchTextStart = searchRange.upperBound
                let searchTextEnd = replaceRange.lowerBound
                
                if searchTextStart < searchTextEnd {
                    let searchText = String(input[searchTextStart..<searchTextEnd])
                        .trimmingCharacters(in: .whitespaces)
                    
                    // Extract replace text after "with" keyword
                    let replaceTextStart = replaceRange.upperBound
                    let replaceText = String(input[replaceTextStart...])
                        .trimmingCharacters(in: .whitespaces)
                    
                    if !searchText.isEmpty && !replaceText.isEmpty {
                        return ReplaceTextPair(searchText: searchText, replaceText: replaceText)
                    }
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Command Name Extraction
    
    /// Extracts command name from the input string
    /// - Parameter input: The natural language input
    /// - Returns: The extracted command name, or nil if not found
    public func extractCommandName(from input: String) -> String? {
        // Keywords that precede command names
        let keywords = ["execute command", "run command", "execute", "run", "run terminal command"]
        
        for keyword in keywords {
            if let keywordRange = input.range(of: keyword, options: .caseInsensitive) {
                let afterKeyword = String(input[keywordRange.upperBound...])
                    .trimmingCharacters(in: .whitespaces)
                
                if !afterKeyword.isEmpty {
                    // Stop at end of input or at certain keywords
                    let stopKeywords = ["in", "at", "file", "line"]
                    var commandName = afterKeyword
                    for stopKeyword in stopKeywords {
                        if let stopRange = commandName.range(of: stopKeyword, options: .caseInsensitive) {
                            commandName = String(commandName[..<stopRange.lowerBound])
                                .trimmingCharacters(in: .whitespaces)
                            break
                        }
                    }
                    
                    if !commandName.isEmpty {
                        return commandName
                    }
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Directory Path Extraction
    
    /// Extracts directory path from the input string
    /// - Parameter input: The natural language input
    /// - Returns: The extracted directory path, or nil if not found
    public func extractDirectoryPath(from input: String) -> String? {
        // Patterns for directory paths (similar to file paths but may not have extensions)
        let patterns = [
            #"/(?:[^/\s]+/)+[^/\s]+"#,  // /path/to/directory
            #"~/(?:[^/\s]+/)*[^/\s]+"#, // ~/path/to/directory
            #"\./(?:[^/\s]+/)+[^/\s]+"#, // ./path/to/directory
            #"['"]/(?:[^'"/\n]+/)+[^'"/\n]+['"]"#,
            #"['"]~/(?:[^'"/\n]+/)*[^'"/\n]+['"]"#
        ]
        
        // Look for directory path after keywords
        let keywords = ["open folder", "folder", "in", "directory", "at"]
        for keyword in keywords {
            if let keywordRange = input.range(of: keyword, options: .caseInsensitive) {
                let afterKeyword = String(input[keywordRange.upperBound...])
                    .trimmingCharacters(in: .whitespaces)
                
                for pattern in patterns {
                    if let range = afterKeyword.range(of: pattern, options: .regularExpression) {
                        var path = String(afterKeyword[range])
                        path = path.trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
                        return path
                    }
                }
            }
        }
        
        return nil
    }
    
    // MARK: - File Name Extraction
    
    /// Extracts file name from the input string
    /// - Parameter input: The natural language input
    /// - Returns: The extracted file name, or nil if not found
    public func extractFileName(from input: String) -> String? {
        // Pattern for file names (must have extension)
        let fileNamePattern = #"\b[^/\s]+\.\w+\b"#
        
        // Look for file name after keywords
        let keywords = ["create file", "file", "new file", "named"]
        for keyword in keywords {
            if let keywordRange = input.range(of: keyword, options: .caseInsensitive) {
                let afterKeyword = String(input[keywordRange.upperBound...])
                    .trimmingCharacters(in: .whitespaces)
                
                // Stop at "in" or "at" keywords
                var searchText = afterKeyword
                if let inRange = searchText.range(of: " in ", options: .caseInsensitive) {
                    searchText = String(searchText[..<inRange.lowerBound])
                }
                if let atRange = searchText.range(of: " at ", options: .caseInsensitive) {
                    searchText = String(searchText[..<atRange.lowerBound])
                }
                
                if let range = searchText.range(of: fileNamePattern, options: .regularExpression) {
                    return String(searchText[range])
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Tab Identifier Extraction
    
    /// Extracts tab identifier (name or index) from the input string
    /// - Parameter input: The natural language input
    /// - Returns: The extracted tab identifier, or nil if not found
    public func extractTabIdentifier(from input: String) -> String? {
        // Look for tab number (1-9)
        let tabNumberPattern = #"tab\s+(\d)"#
        if let regex = try? NSRegularExpression(pattern: tabNumberPattern, options: .caseInsensitive) {
            let range = NSRange(input.startIndex..., in: input)
            if let match = regex.firstMatch(in: input, options: [], range: range),
               match.numberOfRanges > 1 {
                let tabRange = Range(match.range(at: 1), in: input)!
                return String(input[tabRange])
            }
        }
        
        // Look for tab name after keywords
        let keywords = ["switch to tab", "tab", "to tab"]
        for keyword in keywords {
            if let keywordRange = input.range(of: keyword, options: .caseInsensitive) {
                let afterKeyword = String(input[keywordRange.upperBound...])
                    .trimmingCharacters(in: .whitespaces)
                
                // Take first word or identifier after "tab"
                let words = afterKeyword.components(separatedBy: .whitespaces)
                if let firstWord = words.first, !firstWord.isEmpty {
                    return firstWord
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Combined Parameter Extraction
    
    /// Extracts all parameters from the input string
    /// - Parameter input: The natural language input
    /// - Returns: An ExtractedCursorParameters struct with all found parameters
    public func extractAllParameters(from input: String) -> ExtractedCursorParameters {
        let filePath = extractFilePath(from: input)
        let lineNumber = extractLineNumber(from: input)
        let text = extractTextContent(from: input)
        let replaceTexts = extractReplaceTexts(from: input)
        let commandName = extractCommandName(from: input)
        let directoryPath = extractDirectoryPath(from: input)
        let fileName = extractFileName(from: input)
        let tabIdentifier = extractTabIdentifier(from: input)
        
        return ExtractedCursorParameters(
            filePath: filePath,
            lineNumber: lineNumber,
            text: text,
            searchText: replaceTexts?.searchText,
            replaceText: replaceTexts?.replaceText,
            commandName: commandName,
            directoryPath: directoryPath,
            fileName: fileName,
            tabIdentifier: tabIdentifier
        )
    }
}

