import Foundation

// Check if the API key is stored in UserDefaults
let storedKey = UserDefaults.standard.string(forKey: "chatgpt_api_key") ?? "NOT_FOUND"
print("🔑 Stored API key length: \(storedKey.count)")
print("🔑 Key starts with: \(String(storedKey.prefix(10)))...")
print("🔑 Key is empty: \(storedKey.isEmpty)")

if storedKey == "NOT_FOUND" {
    print("❌ API key not found in UserDefaults")
} else if storedKey.isEmpty {
    print("❌ API key is empty")
} else {
    print("✅ API key is stored and not empty")
}

// Test the empty API key behavior
print("🧪 Testing empty API key behavior...")

// Clear any existing API key
UserDefaults.standard.removeObject(forKey: "chatgpt_api_key")

// Test the ChatGPTManager directly
let manager = ChatGPTManager.shared
print("📋 Manager API key length: \(manager.getAPIKey().count)")
print("📋 Manager API key is empty: \(manager.getAPIKey().isEmpty)")

// Test sending a message with empty API key
Task {
    do {
        let response = try await manager.sendMessage("Hello")
        print("❌ Unexpected success: \(response)")
    } catch let error as ChatGPTError {
        print("✅ Expected error caught: \(error)")
        if error == .authenticationError {
            print("✅ Correct error type: authenticationError")
        } else {
            print("❌ Wrong error type: expected authenticationError, got \(error)")
        }
    } catch {
        print("❌ Unexpected error type: \(error)")
    }
}

// Wait for the async task
Thread.sleep(forTimeInterval: 2)
print("✅ Test completed") 