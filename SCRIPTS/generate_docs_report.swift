import Foundation

struct FileAnalysisResult {
    let relativePath: String
    let absolutePath: String
    let fileExtension: String
    let fileSizeBytes: UInt64
    let lastModified: Date
    let lineCount: Int
    let wordCount: Int
    let headings: [String]
    let linkCount: Int
    let imageCount: Int
    let codeBlockCount: Int
    let excerpt: String
}

@discardableResult
func run() -> Int32 {
    let arguments = CommandLine.arguments
    guard arguments.count >= 3 else {
        fputs("Usage: swift generate_docs_report.swift <docs_root_absolute_path> <output_markdown_absolute_path>\n", stderr)
        return 2
    }

    let docsRootPath = arguments[1]
    let outputMarkdownPath = arguments[2]

    let fileManager = FileManager.default
    var isDir: ObjCBool = false
    guard fileManager.fileExists(atPath: docsRootPath, isDirectory: &isDir), isDir.boolValue else {
        fputs("Error: docs root path does not exist or is not a directory: \(docsRootPath)\n", stderr)
        return 3
    }

    let now = ISO8601DateFormatter().string(from: Date())
    var analyses: [FileAnalysisResult] = []

    if let enumerator = fileManager.enumerator(at: URL(fileURLWithPath: docsRootPath), includingPropertiesForKeys: [.isDirectoryKey, .contentModificationDateKey, .fileSizeKey], options: [.skipsHiddenFiles]) {
        for case let url as URL in enumerator {
            do {
                let resourceValues = try url.resourceValues(forKeys: [.isDirectoryKey])
                if resourceValues.isDirectory == true { continue }

                // Only consider regular files
                let absolutePath = url.path
                let relativePath = String(absolutePath.dropFirst(docsRootPath.count)).trimmingCharacters(in: CharacterSet(charactersIn: "/"))

                let attributes = try fileManager.attributesOfItem(atPath: absolutePath)
                let fileSizeBytes = (attributes[.size] as? NSNumber)?.uint64Value ?? 0
                let lastModified = attributes[.modificationDate] as? Date ?? Date.distantPast
                let fileExtension = url.pathExtension.lowercased()

                // Read content as UTF-8; if fails, skip content analysis but still report basics
                let content: String = (try? String(contentsOf: url, encoding: .utf8)) ?? ""

                let lines = content.isEmpty ? [] : content.components(separatedBy: .newlines)
                let lineCount = lines.count
                let wordCount = content.isEmpty ? 0 : content.components(separatedBy: CharacterSet.whitespacesAndNewlines).filter { !$0.isEmpty }.count

                var headings: [String] = []
                var linkCount = 0
                var imageCount = 0
                var codeBlockCount = 0

                if !content.isEmpty {
                    // Headings for Markdown
                    if fileExtension == "md" || fileExtension == "markdown" {
                        headings = lines.compactMap { line in
                            let trimmed = line.trimmingCharacters(in: .whitespaces)
                            if trimmed.hasPrefix("# ") || trimmed.hasPrefix("## ") || trimmed.hasPrefix("### ") || trimmed.hasPrefix("#### ") || trimmed.hasPrefix("##### ") || trimmed.hasPrefix("###### ") {
                                return trimmed
                            }
                            return nil
                        }
                    }

                    // Link counts: Markdown links and raw http(s)
                    linkCount = countMatches(in: content, pattern: #"\[[^\]]+\]\(([^)]+)\)"#) + countMatches(in: content, pattern: #"https?://[\w\-\.\?\,\'/\+&%\$#_=:\;\(\)~]+"#)

                    // Images: Markdown images ![alt](src)
                    imageCount = countMatches(in: content, pattern: #"!\[[^\]]*\]\(([^)]+)\)"#)

                    // Code blocks: ``` occurrences divided by 2 (rounded down)
                    let backtickTriples = countMatches(in: content, pattern: "```")
                    codeBlockCount = backtickTriples / 2
                }

                // Excerpt: first 25 non-empty lines or max 2000 characters
                var excerptLines: [String] = []
                if !lines.isEmpty {
                    for line in lines {
                        excerptLines.append(line)
                        if excerptLines.count >= 25 { break }
                    }
                }
                var excerpt = excerptLines.joined(separator: "\n")
                if excerpt.count > 2000 {
                    let idx = excerpt.index(excerpt.startIndex, offsetBy: 2000)
                    excerpt = String(excerpt[..<idx]) + "\n…"
                }

                analyses.append(FileAnalysisResult(
                    relativePath: relativePath,
                    absolutePath: absolutePath,
                    fileExtension: fileExtension,
                    fileSizeBytes: fileSizeBytes,
                    lastModified: lastModified,
                    lineCount: lineCount,
                    wordCount: wordCount,
                    headings: headings,
                    linkCount: linkCount,
                    imageCount: imageCount,
                    codeBlockCount: codeBlockCount,
                    excerpt: excerpt
                ))
            } catch {
                fputs("Warning: Failed to analyze file: \(url.path) — \(error)\n", stderr)
                continue
            }
        }
    }

    analyses.sort { $0.relativePath.localizedCaseInsensitiveCompare($1.relativePath) == .orderedAscending }

    let markdown = renderMarkdownReport(docsRootPath: docsRootPath, generatedAtISO8601: now, analyses: analyses)

    do {
        try markdown.write(to: URL(fileURLWithPath: outputMarkdownPath), atomically: true, encoding: .utf8)
    } catch {
        fputs("Error: Failed to write output markdown at \(outputMarkdownPath): \(error)\n", stderr)
        return 4
    }

    print("Generated Markdown report: \(outputMarkdownPath)")
    return 0
}

func humanReadableSize(_ bytes: UInt64) -> String {
    let units = ["B", "KB", "MB", "GB", "TB"]
    var size = Double(bytes)
    var unitIndex = 0
    while size >= 1024.0 && unitIndex < units.count - 1 {
        size /= 1024.0
        unitIndex += 1
    }
    let formatted = String(format: unitIndex == 0 ? "%.0f" : "%.2f", size)
    return "\(formatted) \(units[unitIndex])"
}

func countMatches(in text: String, pattern: String) -> Int {
    do {
        let regex = try NSRegularExpression(pattern: pattern, options: [])
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.numberOfMatches(in: text, options: [], range: range)
    } catch {
        return 0
    }
}

func formatDate(_ date: Date) -> String {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter.string(from: date)
}

func sanitizeForCodeFence(_ text: String) -> String {
    // Replace triple backticks with a harmless variant to avoid breaking outer fences
    // Example: ``` becomes ``\`
    return text.replacingOccurrences(of: "```", with: "``\\`")
}

func renderMarkdownReport(docsRootPath: String, generatedAtISO8601: String, analyses: [FileAnalysisResult]) -> String {
    var md: [String] = []
    md.append("# Documentation Detailed Report")
    md.append("")
    md.append("- Generated at: \(generatedAtISO8601)")
    md.append("- Docs root: \(docsRootPath)")
    md.append("- Files scanned: \(analyses.count)")
    md.append("")
    md.append("---")
    md.append("")
    md.append("## Index")
    for item in analyses {
        let anchor = item.relativePath
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: "_", with: "-")
            .lowercased()
        md.append("- [\(item.relativePath)](#\(anchor))")
    }
    md.append("")
    md.append("---")
    md.append("")

    for item in analyses {
        let sectionTitle = item.relativePath.isEmpty ? (item.absolutePath as NSString).lastPathComponent : item.relativePath
        md.append("## \(sectionTitle)")
        md.append("")
        md.append("- Path: `\(item.relativePath.isEmpty ? item.absolutePath : item.relativePath)`")
        md.append("- Type: `\(item.fileExtension.isEmpty ? "(no extension)" : item.fileExtension)`")
        md.append("- Size: \(humanReadableSize(item.fileSizeBytes))")
        md.append("- Last modified: \(formatDate(item.lastModified))")
        md.append("- Lines: \(item.lineCount)")
        md.append("- Words: \(item.wordCount)")
        md.append("- Links: \(item.linkCount)")
        md.append("- Images: \(item.imageCount)")
        md.append("- Code blocks: \(item.codeBlockCount)")

        if !item.headings.isEmpty {
            md.append("")
            md.append("### Detected headings")
            for h in item.headings.prefix(20) {
                md.append("- \(h)")
            }
            if item.headings.count > 20 {
                md.append("- … (\(item.headings.count - 20) more)")
            }
        }

        if !item.excerpt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            md.append("")
            md.append("### Excerpt")
            md.append("```text")
            md.append(sanitizeForCodeFence(item.excerpt))
            md.append("```")
        }

        md.append("")
        md.append("---")
        md.append("")
    }

    return md.joined(separator: "\n")
}

exit(run())


