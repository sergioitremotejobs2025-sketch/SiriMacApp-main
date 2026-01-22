import XCTest
@testable import SiriMacApp

/// Unit tests for parameter extraction from voice input in Cursor commands
@MainActor
final class CursorParameterExtractionTests: XCTestCase {
    
    var parameterExtractor: CursorParameterExtractor!
    
    override func setUp() async throws {
        parameterExtractor = CursorParameterExtractor()
    }
    
    // MARK: - File Path Extraction Tests
    
    func testExtractFilePath_FromOpenFileCommand() {
        let input = "open file at /Users/me/project/file.swift"
        let filePath = parameterExtractor.extractFilePath(from: input)
        XCTAssertEqual(filePath, "/Users/me/project/file.swift", "Should extract full file path")
    }
    
    func testExtractFilePath_WithTildeExpansion() {
        let input = "open ~/Documents/test.swift"
        let filePath = parameterExtractor.extractFilePath(from: input)
        XCTAssertNotNil(filePath, "Should extract path with tilde")
        XCTAssertTrue(filePath?.contains("Documents") ?? false || filePath?.contains("test.swift") ?? false)
    }
    
    func testExtractFilePath_RelativePath() {
        let input = "open file ./src/main.swift"
        let filePath = parameterExtractor.extractFilePath(from: input)
        XCTAssertEqual(filePath, "./src/main.swift", "Should extract relative path")
    }
    
    func testExtractFilePath_WithSpaces() {
        let input = "open file '/Users/me/my project/file with spaces.swift'"
        let filePath = parameterExtractor.extractFilePath(from: input)
        XCTAssertTrue(filePath?.contains("my project") ?? false || filePath?.contains("file with spaces") ?? false, "Should handle paths with spaces")
    }
    
    func testExtractFilePath_NoFilePath_ReturnsNil() {
        let input = "open file"
        let filePath = parameterExtractor.extractFilePath(from: input)
        XCTAssertNil(filePath, "Should return nil when no file path found")
    }
    
    // MARK: - Line Number Extraction Tests
    
    func testExtractLineNumber_FromGoToLineCommand() {
        let input = "go to line 42"
        let lineNumber = parameterExtractor.extractLineNumber(from: input)
        XCTAssertEqual(lineNumber, 42, "Should extract line number")
    }
    
    func testExtractLineNumber_VariousFormats() {
        let testCases = [
            ("line 100", 100),
            ("go to line number 50", 50),
            ("jump to line 25", 25),
            ("navigate to line 200", 200)
        ]
        
        for (input, expected) in testCases {
            let lineNumber = parameterExtractor.extractLineNumber(from: input)
            XCTAssertEqual(lineNumber, expected, "Should extract line number from '\(input)'")
        }
    }
    
    func testExtractLineNumber_InvalidNumber_ReturnsNil() {
        let input = "go to line zero"
        let lineNumber = parameterExtractor.extractLineNumber(from: input)
        XCTAssertNil(lineNumber, "Should return nil for invalid number")
    }
    
    func testExtractLineNumber_NoLineNumber_ReturnsNil() {
        let input = "go to file"
        let lineNumber = parameterExtractor.extractLineNumber(from: input)
        XCTAssertNil(lineNumber, "Should return nil when no line number found")
    }
    
    // MARK: - Text Content Extraction Tests
    
    func testExtractTextContent_FromInsertCommand() {
        let input = "insert text hello world"
        let text = parameterExtractor.extractTextContent(from: input)
        XCTAssertEqual(text, "hello world", "Should extract text content")
    }
    
    func testExtractTextContent_WithQuotes() {
        let input = "insert text \"function example() { }\""
        let text = parameterExtractor.extractTextContent(from: input)
        XCTAssertTrue(text?.contains("function") ?? false, "Should extract quoted text")
    }
    
    func testExtractTextContent_ReplaceCommand() {
        let input = "replace old text with new text"
        let texts = parameterExtractor.extractReplaceTexts(from: input)
        XCTAssertEqual(texts?.searchText, "old text", "Should extract search text")
        XCTAssertEqual(texts?.replaceText, "new text", "Should extract replace text")
    }
    
    func testExtractTextContent_ReplaceCommandAlternativeFormat() {
        let input = "find and replace old with new"
        let texts = parameterExtractor.extractReplaceTexts(from: input)
        XCTAssertEqual(texts?.searchText, "old", "Should extract search text from alternative format")
        XCTAssertEqual(texts?.replaceText, "new", "Should extract replace text from alternative format")
    }
    
    // MARK: - Command Name Extraction Tests
    
    func testExtractCommandName_FromExecuteCommand() {
        let input = "execute command format document"
        let commandName = parameterExtractor.extractCommandName(from: input)
        XCTAssertEqual(commandName, "format document", "Should extract command name")
    }
    
    func testExtractCommandName_VariousFormats() {
        let testCases = [
            ("run command open file", "open file"),
            ("execute git commit", "git commit"),
            ("run terminal command npm install", "npm install")
        ]
        
        for (input, expected) in testCases {
            let commandName = parameterExtractor.extractCommandName(from: input)
            XCTAssertEqual(commandName, expected, "Should extract command name from '\(input)'")
        }
    }
    
    func testExtractCommandName_NoCommand_ReturnsNil() {
        let input = "execute"
        let commandName = parameterExtractor.extractCommandName(from: input)
        XCTAssertNil(commandName, "Should return nil when no command name found")
    }
    
    // MARK: - Directory Path Extraction Tests
    
    func testExtractDirectoryPath_FromOpenFolderCommand() {
        let input = "open folder /Users/me/projects"
        let directoryPath = parameterExtractor.extractDirectoryPath(from: input)
        XCTAssertEqual(directoryPath, "/Users/me/projects", "Should extract directory path")
    }
    
    func testExtractDirectoryPath_FromCreateFileCommand() {
        let input = "create file test.swift in /Users/me/projects"
        let directoryPath = parameterExtractor.extractDirectoryPath(from: input)
        XCTAssertEqual(directoryPath, "/Users/me/projects", "Should extract directory path from create file command")
    }
    
    // MARK: - File Name Extraction Tests
    
    func testExtractFileName_FromCreateFileCommand() {
        let input = "create file test.swift in /Users/me/projects"
        let fileName = parameterExtractor.extractFileName(from: input)
        XCTAssertEqual(fileName, "test.swift", "Should extract file name")
    }
    
    func testExtractFileName_WithExtension() {
        let input = "create new file main.ts"
        let fileName = parameterExtractor.extractFileName(from: input)
        XCTAssertEqual(fileName, "main.ts", "Should extract file name with extension")
    }
    
    // MARK: - Tab Name/Index Extraction Tests
    
    func testExtractTabIdentifier_FromSwitchTabCommand() {
        let input = "switch to tab 3"
        let tabIdentifier = parameterExtractor.extractTabIdentifier(from: input)
        XCTAssertEqual(tabIdentifier, "3", "Should extract tab index")
    }
    
    func testExtractTabIdentifier_TabName() {
        let input = "switch to tab main.swift"
        let tabIdentifier = parameterExtractor.extractTabIdentifier(from: input)
        XCTAssertEqual(tabIdentifier, "main.swift", "Should extract tab name")
    }
    
    // MARK: - Combined Parameter Extraction Tests
    
    func testExtractAllParameters_OpenFileWithLineNumber() {
        let input = "open file /Users/me/file.swift at line 42"
        let params = parameterExtractor.extractAllParameters(from: input)
        
        XCTAssertEqual(params.filePath, "/Users/me/file.swift", "Should extract file path")
        XCTAssertEqual(params.lineNumber, 42, "Should extract line number")
    }
    
    func testExtractAllParameters_InsertTextWithFilePath() {
        let input = "insert text hello world into /Users/me/file.swift"
        let params = parameterExtractor.extractAllParameters(from: input)
        
        XCTAssertEqual(params.text, "hello world", "Should extract text")
        XCTAssertEqual(params.filePath, "/Users/me/file.swift", "Should extract file path")
    }
    
    func testExtractAllParameters_ComplexCommand() {
        let input = "create file utils.ts in ~/projects/utils and insert function example()"
        let params = parameterExtractor.extractAllParameters(from: input)
        
        XCTAssertNotNil(params.fileName, "Should extract file name")
        XCTAssertNotNil(params.directoryPath, "Should extract directory path")
        XCTAssertNotNil(params.text, "Should extract text content")
    }
    
    // MARK: - Edge Cases and Error Handling
    
    func testExtractParameters_EmptyString() {
        let params = parameterExtractor.extractAllParameters(from: "")
        XCTAssertNil(params.filePath, "Should handle empty string")
        XCTAssertNil(params.lineNumber, "Should handle empty string")
    }
    
    func testExtractParameters_SpecialCharacters() {
        let input = "open file /Users/me/test@file#2.swift"
        let filePath = parameterExtractor.extractFilePath(from: input)
        XCTAssertNotNil(filePath, "Should handle special characters in paths")
    }
    
    func testExtractParameters_UnicodeText() {
        let input = "insert text こんにちは"
        let text = parameterExtractor.extractTextContent(from: input)
        XCTAssertEqual(text, "こんにちは", "Should handle Unicode text")
    }
}

