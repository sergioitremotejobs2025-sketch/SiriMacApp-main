import Foundation

public struct AnimationErrorMetrics: Codable, Equatable {
    let errorCount: Int
    let errorRate: Double
    let lastError: String?
    let errorTypes: [String]
    
    public init(errorCount: Int, errorRate: Double, lastError: String?, errorTypes: [String]) {
        self.errorCount = errorCount
        self.errorRate = errorRate
        self.lastError = lastError
        self.errorTypes = errorTypes
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        errorCount = try container.decode(Int.self, forKey: .errorCount)
        errorRate = try container.decode(Double.self, forKey: .errorRate)
        lastError = try container.decodeIfPresent(String.self, forKey: .lastError)
        errorTypes = try container.decode([String].self, forKey: .errorTypes)
    }
    
    private enum CodingKeys: String, CodingKey {
        case errorCount, errorRate, lastError, errorTypes
    }
}

// Type alias for backward compatibility
public typealias ErrorMetrics = AnimationErrorMetrics 