import XCTest

final class ServiceProtocolDocumentationTests: XCTestCase {
    func testAllServiceProtocolsHaveSwiftDocComments() throws {
        let fm = FileManager.default
        let thisFileURL = URL(fileURLWithPath: #file)
        var current = thisFileURL.deletingLastPathComponent() // SiriMacAppTests
        // Walk up to repo root by searching for Sources directory
        var repoRoot: URL? = nil
        for _ in 0..<5 {
            let candidate = current.deletingLastPathComponent()
            let sources = candidate.appendingPathComponent("Sources/SiriMacApp/Services/ServiceProtocols.swift")
            if fm.fileExists(atPath: sources.path) {
                repoRoot = candidate
                break
            }
            current = candidate
        }
        guard let root = repoRoot else {
            XCTFail("Could not locate repository root containing Sources/SiriMacApp/Services/ServiceProtocols.swift")
            return
        }
        let serviceProtocolsPath = root.appendingPathComponent("Sources/SiriMacApp/Services/ServiceProtocols.swift")
        let content = try String(contentsOf: serviceProtocolsPath, encoding: .utf8)
        let lines = content.components(separatedBy: .newlines)

        let protocolNames: [String] = [
            "TaskCountingService",
            "TaskReaderService",
            "TaskWriterService",
            "NoteReaderService",
            "NoteWriterService",
            "ProjectReaderService",
            "ProjectWriterService",
            "SubtaskReaderService",
            "SubtaskWriterService",
            "FileAttachmentReaderService",
            "FileAttachmentWriterService",
            "TimeTrackingControlService",
            "TimeTrackingReaderService",
            "TaskManagementService",
            "ProjectManagementService",
            "ConfigurableServiceProtocol",
            "ErrorProneServiceProtocol",
            "SlowServiceProtocol",
            "ValidationServiceProtocol"
        ]

        var missingDocs: [String] = []
        for proto in protocolNames {
            guard let idx = lines.firstIndex(where: { $0.contains("protocol \(proto)") }) else {
                XCTFail("Protocol not found: \(proto)")
                continue
            }
            let start = max(0, idx - 3)
            let preceding = lines[start..<idx]
            let hasDoc = preceding.contains(where: { $0.trimmingCharacters(in: .whitespaces).hasPrefix("///") })
            if !hasDoc {
                missingDocs.append(proto)
            }
        }

        if !missingDocs.isEmpty {
            XCTFail("Missing SwiftDoc comments for protocols: \(missingDocs.joined(separator: ", "))")
        }
    }
}


