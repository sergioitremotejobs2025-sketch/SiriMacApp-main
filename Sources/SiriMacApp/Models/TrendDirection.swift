public enum TrendDirection: String, Codable, CaseIterable {
    case improving
    case stable
    case declining
    
    public var rawValue: String {
        switch self {
        case .improving: return "improving"
        case .stable: return "stable"
        case .declining: return "declining"
        }
    }
} 