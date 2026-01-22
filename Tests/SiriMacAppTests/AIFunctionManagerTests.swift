import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class AIFunctionManagerTests: XCTestCase {
    
    func testAIFunctionManagerExists() throws {
        // This test will fail until we create the component
        let manager = AIFunctionManager()
        XCTAssertNotNil(manager)
    }
    
    func testAIFunctionManagerCanRegisterFunctions() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "test_function", description: "Test function", parameters: [:])
        
        let success = manager.registerFunction(function)
        XCTAssertTrue(success)
    }
    
    func testAIFunctionManagerCanExecuteFunctions() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "test_function", description: "Test function", parameters: [:])
        
        let registerSuccess = manager.registerFunction(function)
        XCTAssertTrue(registerSuccess)
        let result = manager.executeFunction("test_function", with: [:])
        XCTAssertNotNil(result)
    }
    
    func testAIFunctionManagerCanListAvailableFunctions() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "test_function", description: "Test function", parameters: [:])
        
        _ = manager.registerFunction(function)
        let functions = manager.listAvailableFunctions()
        XCTAssertEqual(functions.count, 4) // 3 default + 1 test function
        XCTAssertTrue(functions.contains { $0.name == "test_function" })
    }
    
    func testAIFunctionManagerCanValidateFunctionParameters() throws {
        let manager = AIFunctionManager()
        let parameters = ["param1": "string", "param2": "number"]
        let function = AIFunctionDefinition(name: "test_function", description: "Test function", parameters: parameters)
        
        _ = manager.registerFunction(function)
        let isValid = manager.validateFunctionParameters("test_function", parameters: ["param1": "value", "param2": 42])
        XCTAssertTrue(isValid)
    }
    
    func testAIFunctionManagerCanHandleFunctionErrors() throws {
        let manager = AIFunctionManager()
        let result = manager.executeFunction("nonexistent_function", with: [:])
        XCTAssertNil(result)
    }
    
    func testAIFunctionManagerCanManageFunctionPermissions() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "restricted_function", description: "Restricted function", parameters: [:])
        
        _ = manager.registerFunction(function, requiresPermission: true)
        let hasPermission = manager.checkFunctionPermission("restricted_function")
        XCTAssertFalse(hasPermission) // Default should be false
    }
    
    func testAIFunctionManagerCanTrackFunctionUsage() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "tracked_function", description: "Tracked function", parameters: [:])
        
        _ = manager.registerFunction(function)
        _ = manager.executeFunction("tracked_function", with: [:])
        let usage = manager.getFunctionUsage("tracked_function")
        XCTAssertEqual(usage, 1)
    }
    
    func testAIFunctionManagerCanHandleAsyncFunctions() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "async_function", description: "Async function", parameters: [:])
        
        _ = manager.registerFunction(function, isAsync: true)
        let isAsync = manager.isFunctionAsync("async_function")
        XCTAssertTrue(isAsync)
    }
    
    func testAIFunctionManagerCanManageFunctionDependencies() throws {
        let manager = AIFunctionManager()
        let dependency = AIFunctionDefinition(name: "dependency", description: "Dependency function", parameters: [:])
        let function = AIFunctionDefinition(name: "dependent_function", description: "Dependent function", parameters: [:])
        
        _ = manager.registerFunction(dependency)
        _ = manager.registerFunction(function, dependencies: ["dependency"])
        
        let dependencies = manager.getFunctionDependencies("dependent_function")
        XCTAssertEqual(dependencies.count, 1)
        XCTAssertEqual(dependencies.first, "dependency")
    }
    
    func testAIFunctionManagerCanHandleFunctionVersioning() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "versioned_function", description: "Versioned function", parameters: [:])
        
        _ = manager.registerFunction(function, version: "1.0.0")
        let version = manager.getFunctionVersion("versioned_function")
        XCTAssertEqual(version, "1.0.0")
    }
    
    func testAIFunctionManagerCanManageFunctionCategories() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "categorized_function", description: "Categorized function", parameters: [:])
        
        _ = manager.registerFunction(function, category: "utility")
        let category = manager.getFunctionCategory("categorized_function")
        XCTAssertEqual(category, "utility")
    }
    
    func testAIFunctionManagerCanHandleFunctionTimeouts() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "timeout_function", description: "Timeout function", parameters: [:])
        
        _ = manager.registerFunction(function, timeout: 5.0)
        let timeout = manager.getFunctionTimeout("timeout_function")
        XCTAssertEqual(timeout, 5.0)
    }
    
    func testAIFunctionManagerCanManageFunctionRetries() throws {
        let manager = AIFunctionManager()
        let function = AIFunctionDefinition(name: "retry_function", description: "Retry function", parameters: [:])
        
        _ = manager.registerFunction(function, maxRetries: 3)
        let maxRetries = manager.getFunctionMaxRetries("retry_function")
        XCTAssertEqual(maxRetries, 3)
    }
    
    func testAIFunctionManagerCanHandleFunctionFallbacks() throws {
        let manager = AIFunctionManager()
        let fallback = AIFunctionDefinition(name: "fallback_function", description: "Fallback function", parameters: [:])
        let function = AIFunctionDefinition(name: "main_function", description: "Main function", parameters: [:])
        
        _ = manager.registerFunction(fallback)
        _ = manager.registerFunction(function, fallbackFunction: "fallback_function")
        
        let fallbackName = manager.getFunctionFallback("main_function")
        XCTAssertEqual(fallbackName, "fallback_function")
    }
}
