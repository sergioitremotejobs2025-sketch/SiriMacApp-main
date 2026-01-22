public struct QualityGateResult: Codable, Equatable, Sendable {
    let name: String
    let passed: Bool
    let threshold: Double
    let actualValue: Double
    let description: String
    let recommendations: [String]
    
    public init(name: String, passed: Bool, threshold: Double, actualValue: Double, description: String, recommendations: [String]) {
        self.name = name
        self.passed = passed
        self.threshold = threshold
        self.actualValue = actualValue
        self.description = description
        self.recommendations = recommendations
    }
} 