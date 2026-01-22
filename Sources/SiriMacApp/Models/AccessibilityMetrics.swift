public struct AccessibilityMetrics: Codable, Equatable {
    let voiceOverCompatible: Bool
    let keyboardNavigable: Bool
    let highContrastSupported: Bool
    let screenReaderCompatible: Bool
    let overallScore: Double
    
    public init(voiceOverCompatible: Bool, keyboardNavigable: Bool, highContrastSupported: Bool, screenReaderCompatible: Bool, overallScore: Double) {
        self.voiceOverCompatible = voiceOverCompatible
        self.keyboardNavigable = keyboardNavigable
        self.highContrastSupported = highContrastSupported
        self.screenReaderCompatible = screenReaderCompatible
        self.overallScore = overallScore
    }
} 