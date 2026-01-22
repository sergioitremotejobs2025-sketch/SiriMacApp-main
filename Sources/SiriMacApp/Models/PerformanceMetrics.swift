public struct PerformanceMetrics: Codable, Equatable {
    let responseTime: Double
    let cpuUsage: Double
    let frameRate: Double
    let throughput: Double
    let memoryUsage: Double
    
    public init(responseTime: Double, cpuUsage: Double, frameRate: Double, throughput: Double, memoryUsage: Double = 0.0) {
        self.responseTime = responseTime
        self.cpuUsage = cpuUsage
        self.frameRate = frameRate
        self.throughput = throughput
        self.memoryUsage = memoryUsage
    }
} 