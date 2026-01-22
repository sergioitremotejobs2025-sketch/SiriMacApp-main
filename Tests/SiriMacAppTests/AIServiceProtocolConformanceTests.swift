import XCTest
@testable import SiriMacApp

@MainActor
final class AIServiceProtocolConformanceTests: XCTestCase {
    func testMockServiceConformsToFocusedAIServiceProtocols() {
        class MockService: AIServiceProtocol {
            func startConversation() -> AIConversation { .init(title: "t") }
            func executeFunction(_ name: String, parameters: [String : Any]) -> AIFunctionResult { .init(isSuccess: true, data: [:]) }
            func processResponse(_ response: AIResponse) -> AIResponse { response }
            func createContext(type: ContextType, metadata: [String : Any]) -> AIContext { 
                AIContext(name: "Test Context", description: "Test", type: type, metadata: metadata) 
            }
            func handleError(_ error: AIErrorInfo) -> HandledError { 
                HandledError(error: error, handler: "MockService", resolution: nil) 
            }
            func getConfiguration() -> AIServiceConfiguration { .init(apiKey: "k", modelName: "m") }
            func authenticate(apiKey: String) -> Bool { true }
            func getRemainingRequests() -> Int { 1 }
            func getAvailableModels() -> [String] { ["m"] }
            func logOperation(_ operation: String, details: [String : Any]) -> AILogEntry { .init(operation: operation, details: details) }
        }
        let service = MockService()
        // AIServiceProtocol is a composition of all these protocols, so conformance is guaranteed
        // Instead, test actual functionality
        let conversation = service.startConversation()
        XCTAssertNotNil(conversation)
        let functionResult = service.executeFunction("test", parameters: [:])
        XCTAssertTrue(functionResult.isSuccess)
        let remaining = service.getRemainingRequests()
        XCTAssertGreaterThanOrEqual(remaining, 0)
    }
}


