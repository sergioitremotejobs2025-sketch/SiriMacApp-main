# Animation System Troubleshooting Guide

## Project 3 Task 3.0.7: Animation System Documentation and Developer Guide

### Table of Contents
1. [Common Issues](#common-issues)
2. [Performance Problems](#performance-problems)
3. [Accessibility Issues](#accessibility-issues)
4. [Analytics Problems](#analytics-problems)
5. [Quality Gate Failures](#quality-gate-failures)
6. [Integration Issues](#integration-issues)
7. [Debug Tools](#debug-tools)
8. [Getting Help](#getting-help)

---

## Common Issues

### Issue 1: Animations Not Working

**Symptoms:**
- No visual feedback when applying polish
- Animations appear to be disabled
- No haptic feedback

**Diagnosis:**
```swift
// Check if UI polish manager is properly initialized
let uiPolishManager = UIPolishAndRefinementsManager()
let testView = Text("Test")
let result = await uiPolishManager.applyCompletePolish(to: testView, configuration: .default)
print("Polish result: \(result)")
```

**Solutions:**

1. **Check Configuration:**
```swift
// Ensure proper configuration is used
await uiPolishManager.applyCompletePolish(
    to: view,
    configuration: .default // Try different configurations
)
```

2. **Verify Theme Selection:**
```swift
// Check if theme is properly selected
print("Current theme: \(themeManager.selectedTheme.name)")
print("Theme reduced motion: \(themeManager.selectedTheme.reducedMotion)")
```

3. **Test with Different Configurations:**
```swift
// Try different configurations
let configurations: [PolishConfiguration] = [.default, .minimal, .performance, .accessibility]

for config in configurations {
    let result = await uiPolishManager.applyCompletePolish(to: view, configuration: config)
    print("Config \(config): \(result)")
}
```

### Issue 2: Theme Not Changing

**Symptoms:**
- Theme selection doesn't take effect
- UI doesn't update when theme changes
- Theme properties not reflecting changes

**Diagnosis:**
```swift
// Check theme manager state
print("Available themes: \(themeManager.themes.map { $0.name })")
print("Selected theme: \(themeManager.selectedTheme.name)")

// Test theme selection
themeManager.selectTheme(.expressive)
print("After selection: \(themeManager.selectedTheme.name)")
```

**Solutions:**

1. **Force UI Update:**
```swift
// Trigger UI update after theme change
@MainActor
func changeTheme(_ theme: AnimationTheme) {
    themeManager.selectTheme(theme)
    // Force UI refresh
    DispatchQueue.main.async {
        // Trigger view update
    }
}
```

2. **Check Theme Properties:**
```swift
// Verify theme properties are correct
let theme = themeManager.selectedTheme
print("Theme ID: \(theme.id)")
print("Reduced motion: \(theme.reducedMotion)")
print("High contrast: \(theme.highContrast)")
print("Accessibility aware: \(theme.accessibilityAware)")
```

3. **Reset Theme Manager:**
```swift
// Recreate theme manager if needed
let newThemeManager = AnimationThemeManager()
newThemeManager.selectTheme(.gentle)
```

### Issue 3: Analytics Not Recording

**Symptoms:**
- No analytics data being collected
- Analytics count remains at zero
- Privacy settings not working

**Diagnosis:**
```swift
// Check analytics manager state
print("Analytics enabled: \(analyticsManager.privacySettings.isAnalyticsEnabled)")
print("Analytics count: \(analyticsManager.analyticsData.count)")

// Test analytics recording
let testAnalytics = AnimationAnalytics(
    sessionId: "test",
    timestamp: Date(),
    themeId: "gentle",
    animationType: "test",
    duration: 0.5,
    performanceMetrics: .init(frameRate: 60.0, cpuUsage: 5.0, memoryUsage: 50.0),
    accessibilitySettings: .init(reducedMotion: false, highContrast: false, voiceOverEnabled: false),
    userActions: []
)
analyticsManager.recordAnalytics(testAnalytics)
print("After recording: \(analyticsManager.analyticsData.count)")
```

**Solutions:**

1. **Enable Analytics:**
```swift
// Enable analytics if disabled
analyticsManager.updatePrivacySettings(AnalyticsPrivacySettings(
    isAnalyticsEnabled: true,
    dataRetentionDays: 30,
    includePerformanceData: true,
    includeAccessibilityData: true
))
```

2. **Check Privacy Settings:**
```swift
// Verify privacy settings
let settings = analyticsManager.privacySettings
print("Analytics enabled: \(settings.isAnalyticsEnabled)")
print("Data retention: \(settings.dataRetentionDays) days")
print("Performance data: \(settings.includePerformanceData)")
print("Accessibility data: \(settings.includeAccessibilityData)")
```

3. **Clear and Reset:**
```swift
// Clear existing data and reset
analyticsManager.clearAnalyticsData()
print("After clearing: \(analyticsManager.analyticsData.count)")
```

---

## Performance Problems

### Issue 4: Slow Animations

**Symptoms:**
- Animations are choppy or slow
- Frame rate drops during animations
- High CPU usage during animations

**Diagnosis:**
```swift
// Monitor performance metrics
func monitorPerformance() {
    let startTime = CFAbsoluteTimeGetCurrent()
    
    // Perform animation
    await uiPolishManager.applyCompletePolish(to: view, configuration: .default)
    
    let endTime = CFAbsoluteTimeGetCurrent()
    let duration = endTime - startTime
    
    print("Animation duration: \(duration)s")
    
    // Check if duration is acceptable (should be < 0.1s)
    if duration > 0.1 {
        print("Warning: Animation is too slow")
    }
}
```

**Solutions:**

1. **Use Performance Configuration:**
```swift
// Switch to performance-optimized configuration
await uiPolishManager.applyCompletePolish(
    to: view,
    configuration: .performance
)
```

2. **Select Minimal Theme:**
```swift
// Use minimal theme for better performance
themeManager.selectTheme(.minimal)
```

3. **Reduce Animation Complexity:**
```swift
// Use simpler animations
await uiPolishManager.applyVisualFeedback(to: view, type: .fade)
await uiPolishManager.applyHapticFeedback(type: .light)
```

### Issue 5: High Memory Usage

**Symptoms:**
- Memory usage increases during animations
- App becomes unresponsive
- Memory warnings in console

**Diagnosis:**
```swift
// Monitor memory usage
func checkMemoryUsage() {
    var info = mach_task_basic_info()
    var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
    
    let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
        $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
            task_info(mach_task_self_,
                     task_flavor_t(MACH_TASK_BASIC_INFO),
                     $0,
                     &count)
        }
    }
    
    if kerr == KERN_SUCCESS {
        let memoryUsageMB = Double(info.resident_size) / 1024.0 / 1024.0
        print("Memory usage: \(memoryUsageMB) MB")
        
        if memoryUsageMB > 100 {
            print("Warning: High memory usage detected")
        }
    }
}
```

**Solutions:**

1. **Limit Concurrent Animations:**
```swift
// Limit number of concurrent animations
let maxConcurrentAnimations = 5
var activeAnimations = 0

func applyAnimationWithLimit(to view: some View) async {
    guard activeAnimations < maxConcurrentAnimations else {
        print("Too many concurrent animations")
        return
    }
    
    activeAnimations += 1
    defer { activeAnimations -= 1 }
    
    await uiPolishManager.applyCompletePolish(to: view, configuration: .performance)
}
```

2. **Clear Analytics Data:**
```swift
// Clear old analytics data to free memory
func clearOldAnalyticsData() {
    let calendar = Calendar.current
    let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
    
    analyticsManager.analyticsData.removeAll { analytics in
        analytics.timestamp < thirtyDaysAgo
    }
}
```

---

## Accessibility Issues

### Issue 6: Reduced Motion Not Working

**Symptoms:**
- Animations still play when reduced motion is enabled
- No fallback animations provided
- Accessibility settings ignored

**Diagnosis:**
```swift
// Check accessibility settings
func checkAccessibilitySettings() {
    let settings = getCurrentAccessibilitySettings()
    print("Reduced motion: \(settings.reducedMotion)")
    print("High contrast: \(settings.highContrast)")
    print("VoiceOver enabled: \(settings.voiceOverEnabled)")
}

// Test with reduced motion
func testReducedMotion() async {
    let settings = AnimationAnalytics.AccessibilitySettings(
        reducedMotion: true,
        highContrast: false,
        voiceOverEnabled: false
    )
    
    // Should use minimal animations
    await uiPolishManager.applyCompletePolish(
        to: view,
        configuration: .minimal
    )
}
```

**Solutions:**

1. **Use Accessibility Configuration:**
```swift
// Always use accessibility configuration when reduced motion is enabled
func applyAccessibilityAwareAnimation(to view: some View) async {
    let settings = getCurrentAccessibilitySettings()
    
    if settings.reducedMotion {
        await uiPolishManager.applyCompletePolish(
            to: view,
            configuration: .accessibility
        )
    } else {
        await uiPolishManager.applyCompletePolish(
            to: view,
            configuration: .default
        )
    }
}
```

2. **Check Theme Compatibility:**
```swift
// Ensure theme supports reduced motion
func selectAccessibilityCompatibleTheme() {
    let themes = themeManager.themes.filter { $0.reducedMotion }
    if let accessibleTheme = themes.first {
        themeManager.selectTheme(accessibleTheme)
    }
}
```

### Issue 7: VoiceOver Compatibility

**Symptoms:**
- VoiceOver doesn't announce animations
- Screen reader users can't understand what's happening
- Accessibility labels missing

**Diagnosis:**
```swift
// Test VoiceOver compatibility
func testVoiceOverCompatibility() async {
    let settings = AnimationAnalytics.AccessibilitySettings(
        reducedMotion: false,
        highContrast: false,
        voiceOverEnabled: true
    )
    
    // Apply VoiceOver-compatible animation
    await uiPolishManager.applyCompletePolish(
        to: view,
        configuration: .accessibility
    )
}
```

**Solutions:**

1. **Add Accessibility Labels:**
```swift
// Add accessibility labels to animated views
Text("Animated Content")
    .accessibilityLabel("Animated content with smooth transitions")
    .accessibilityHint("This content animates when tapped")
```

2. **Use Accessibility Configuration:**
```swift
// Always use accessibility configuration with VoiceOver
if getCurrentAccessibilitySettings().voiceOverEnabled {
    await uiPolishManager.applyCompletePolish(
        to: view,
        configuration: .accessibility
    )
}
```

---

## Analytics Problems

### Issue 8: Analytics Data Corruption

**Symptoms:**
- Analytics data contains invalid values
- Performance metrics are unrealistic
- Data structure errors

**Diagnosis:**
```swift
// Validate analytics data
func validateAnalyticsData() {
    for analytics in analyticsManager.analyticsData {
        // Check for invalid values
        if analytics.duration < 0 || analytics.duration > 10 {
            print("Invalid duration: \(analytics.duration)")
        }
        
        if analytics.performanceMetrics.frameRate < 0 || analytics.performanceMetrics.frameRate > 120 {
            print("Invalid frame rate: \(analytics.performanceMetrics.frameRate)")
        }
        
        if analytics.performanceMetrics.cpuUsage < 0 || analytics.performanceMetrics.cpuUsage > 100 {
            print("Invalid CPU usage: \(analytics.performanceMetrics.cpuUsage)")
        }
    }
}
```

**Solutions:**

1. **Validate Data Before Recording:**
```swift
// Validate analytics before recording
func recordValidatedAnalytics(_ analytics: AnimationAnalytics) {
    guard analytics.duration >= 0 && analytics.duration <= 10 else {
        print("Invalid duration, skipping analytics")
        return
    }
    
    guard analytics.performanceMetrics.frameRate >= 0 && analytics.performanceMetrics.frameRate <= 120 else {
        print("Invalid frame rate, skipping analytics")
        return
    }
    
    analyticsManager.recordAnalytics(analytics)
}
```

2. **Clear Corrupted Data:**
```swift
// Remove corrupted analytics data
func clearCorruptedAnalytics() {
    analyticsManager.analyticsData.removeAll { analytics in
        analytics.duration < 0 || analytics.duration > 10 ||
        analytics.performanceMetrics.frameRate < 0 || analytics.performanceMetrics.frameRate > 120 ||
        analytics.performanceMetrics.cpuUsage < 0 || analytics.performanceMetrics.cpuUsage > 100
    }
}
```

### Issue 9: Analytics Privacy Violations

**Symptoms:**
- Analytics collecting data when disabled
- Privacy settings not respected
- Data retention violations

**Diagnosis:**
```swift
// Check privacy compliance
func checkPrivacyCompliance() {
    let settings = analyticsManager.privacySettings
    
    if !settings.isAnalyticsEnabled && !analyticsManager.analyticsData.isEmpty {
        print("Warning: Analytics data exists when disabled")
    }
    
    // Check data retention
    let calendar = Calendar.current
    let retentionDate = calendar.date(byAdding: .day, value: -settings.dataRetentionDays, to: Date()) ?? Date()
    
    let oldData = analyticsManager.analyticsData.filter { analytics in
        analytics.timestamp < retentionDate
    }
    
    if !oldData.isEmpty {
        print("Warning: Old analytics data should be deleted")
    }
}
```

**Solutions:**

1. **Enforce Privacy Settings:**
```swift
// Enforce privacy settings
func recordAnalyticsWithPrivacyCheck(_ analytics: AnimationAnalytics) {
    guard analyticsManager.privacySettings.isAnalyticsEnabled else {
        print("Analytics disabled, skipping recording")
        return
    }
    
    analyticsManager.recordAnalytics(analytics)
}
```

2. **Implement Data Retention:**
```swift
// Implement automatic data retention
func enforceDataRetention() {
    let settings = analyticsManager.privacySettings
    let calendar = Calendar.current
    let retentionDate = calendar.date(byAdding: .day, value: -settings.dataRetentionDays, to: Date()) ?? Date()
    
    analyticsManager.analyticsData.removeAll { analytics in
        analytics.timestamp < retentionDate
    }
}
```

---

## Quality Gate Failures

### Issue 10: Quality Gates Consistently Failing

**Symptoms:**
- Quality score below threshold
- Multiple quality gates failing
- Performance benchmarks not met

**Diagnosis:**
```swift
// Run quality check and analyze failures
func analyzeQualityFailures() async {
    await qualityManager.runQualityCheck()
    
    if let report = qualityManager.currentReport {
        print("Overall quality score: \(report.overallScore)%")
        print("Passed gates: \(report.passedGates)/\(report.totalGates)")
        
        for failedGate in report.failedGates {
            print("Failed gate: \(failedGate.name)")
            print("  Current value: \(failedGate.currentValue)")
            print("  Threshold: \(failedGate.threshold)")
            print("  Category: \(failedGate.category)")
        }
        
        for recommendation in report.recommendations {
            print("Recommendation: \(recommendation)")
        }
    }
}
```

**Solutions:**

1. **Address Performance Issues:**
```swift
// Fix performance-related quality gate failures
func fixPerformanceIssues() async {
    // Switch to performance-optimized theme
    themeManager.selectTheme(.minimal)
    
    // Use performance configuration
    await uiPolishManager.applyCompletePolish(
        to: view,
        configuration: .performance
    )
    
    // Monitor performance metrics
    let analytics = AnimationAnalytics(
        sessionId: "performance-fix",
        timestamp: Date(),
        themeId: themeManager.selectedTheme.id,
        animationType: "performance-test",
        duration: 0.1,
        performanceMetrics: .init(frameRate: 60.0, cpuUsage: 3.0, memoryUsage: 30.0),
        accessibilitySettings: .init(reducedMotion: false, highContrast: false, voiceOverEnabled: false),
        userActions: []
    )
    analyticsManager.recordAnalytics(analytics)
}
```

2. **Fix Accessibility Issues:**
```swift
// Fix accessibility-related quality gate failures
func fixAccessibilityIssues() async {
    // Ensure accessibility compliance
    let settings = getCurrentAccessibilitySettings()
    
    if settings.reducedMotion {
        await uiPolishManager.applyCompletePolish(
            to: view,
            configuration: .accessibility
        )
    }
    
    // Select accessibility-aware theme
    themeManager.selectTheme(.minimal)
}
```

---

## Integration Issues

### Issue 11: Integration with Existing Code

**Symptoms:**
- Conflicts with existing animation code
- Duplicate functionality
- Integration complexity

**Diagnosis:**
```swift
// Check for conflicts with existing code
func checkIntegrationConflicts() {
    // Look for existing animation code
    let existingAnimations = findExistingAnimations()
    print("Found \(existingAnimations.count) existing animations")
    
    // Check for conflicts
    for animation in existingAnimations {
        print("Potential conflict: \(animation)")
    }
}
```

**Solutions:**

1. **Gradual Migration:**
```swift
// Gradually migrate existing animations
func migrateExistingAnimations() {
    // Phase 1: Add Animation System alongside existing code
    let animationSystem = AnimationSystem()
    
    // Phase 2: Replace animations one by one
    // Replace existing animation with Animation System
    // await uiPolishManager.applyCompletePolish(to: view, configuration: .default)
    
    // Phase 3: Remove old animation code
    // Remove existing animation implementation
}
```

2. **Compatibility Layer:**
```swift
// Create compatibility layer
class AnimationCompatibilityLayer {
    private let uiPolishManager = UIPolishAndRefinementsManager()
    
    func applyLegacyAnimation(to view: some View) async {
        // Convert legacy animation to Animation System
        await uiPolishManager.applyCompletePolish(
            to: view,
            configuration: .default
        )
    }
}
```

### Issue 12: Build and Compilation Errors

**Symptoms:**
- Compilation errors when integrating
- Missing dependencies
- Build failures

**Diagnosis:**
```swift
// Check build configuration
func checkBuildConfiguration() {
    // Verify Swift version
    #if swift(>=5.9)
    print("Swift version: 5.9+")
    #else
    print("Warning: Swift version too old")
    #endif
    
    // Check macOS version
    if #available(macOS 14.0, *) {
        print("macOS version: 14.0+")
    } else {
        print("Warning: macOS version too old")
    }
}
```

**Solutions:**

1. **Update Dependencies:**
```swift
// Update Package.swift dependencies
// Add required dependencies to your project
```

2. **Fix Import Issues:**
```swift
// Ensure proper imports
import SwiftUI
import Foundation
@testable import SiriMacApp // If using testable import
```

---

## Debug Tools

### Debug Dashboard

```swift
// Create debug dashboard
struct AnimationDebugDashboard: View {
    @StateObject private var themeManager = AnimationThemeManager()
    @StateObject private var analyticsManager = AnimationAnalyticsManager()
    @StateObject private var qualityManager: AnimationQualityGateManager
    
    var body: some View {
        VStack {
            Text("Animation System Debug Dashboard")
                .font(.title)
            
            // Theme information
            VStack(alignment: .leading) {
                Text("Current Theme: \(themeManager.selectedTheme.name)")
                Text("Reduced Motion: \(themeManager.selectedTheme.reducedMotion ? "Yes" : "No")")
                Text("High Contrast: \(themeManager.selectedTheme.highContrast ? "Yes" : "No")")
            }
            .padding()
            
            // Analytics information
            VStack(alignment: .leading) {
                Text("Analytics Count: \(analyticsManager.analyticsData.count)")
                Text("Analytics Enabled: \(analyticsManager.privacySettings.isAnalyticsEnabled ? "Yes" : "No")")
            }
            .padding()
            
            // Quality information
            if let report = qualityManager.currentReport {
                VStack(alignment: .leading) {
                    Text("Quality Score: \(String(format: "%.1f", report.overallScore))%")
                    Text("Passed Gates: \(report.passedGates)/\(report.totalGates)")
                }
                .padding()
            }
            
            // Debug actions
            Button("Run Quality Check") {
                Task {
                    await qualityManager.runQualityCheck()
                }
            }
            
            Button("Clear Analytics") {
                analyticsManager.clearAnalyticsData()
            }
            
            Button("Reset Theme") {
                themeManager.selectTheme(.gentle)
            }
        }
        .padding()
    }
}
```

### Performance Monitor

```swift
// Create performance monitor
class AnimationPerformanceMonitor: ObservableObject {
    @Published var currentFrameRate: Double = 0
    @Published var currentCPUUsage: Double = 0
    @Published var currentMemoryUsage: Double = 0
    
    func startMonitoring() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.updateMetrics()
        }
    }
    
    private func updateMetrics() {
        // Update performance metrics
        currentFrameRate = getCurrentFrameRate()
        currentCPUUsage = getCurrentCPUUsage()
        currentMemoryUsage = getCurrentMemoryUsage()
    }
    
    private func getCurrentFrameRate() -> Double {
        // Implement frame rate measurement
        return 60.0
    }
    
    private func getCurrentCPUUsage() -> Double {
        // Implement CPU usage measurement
        return 5.0
    }
    
    private func getCurrentMemoryUsage() -> Double {
        // Implement memory usage measurement
        return 50.0
    }
}
```

---

## Getting Help

### Self-Diagnosis Checklist

Before seeking help, check:

- [ ] All dependencies are properly installed
- [ ] Swift and macOS versions meet requirements
- [ ] Privacy settings are correctly configured
- [ ] Theme is properly selected
- [ ] Analytics is enabled (if needed)
- [ ] Quality gates are passing
- [ ] No compilation errors

### Debug Information to Collect

When reporting issues, include:

1. **Environment Information:**
   - Xcode version
   - Swift version
   - macOS version
   - Device information

2. **Error Details:**
   - Exact error messages
   - Stack traces
   - Console logs

3. **Reproduction Steps:**
   - Step-by-step instructions
   - Sample code
   - Expected vs actual behavior

4. **System State:**
   - Current theme
   - Analytics settings
   - Quality gate status
   - Performance metrics

### Support Channels

1. **Documentation:** Check the API documentation and other guides
2. **GitHub Issues:** Report bugs and feature requests
3. **Community:** Join the developer community for discussions
4. **Examples:** Review integration examples and sample code

### Common Solutions Summary

| Issue | Quick Fix |
|-------|-----------|
| Animations not working | Check configuration and theme selection |
| Performance problems | Use `.performance` configuration and minimal theme |
| Accessibility issues | Use `.accessibility` configuration |
| Analytics not recording | Enable analytics in privacy settings |
| Quality gate failures | Run quality check and address specific failures |
| Integration conflicts | Use gradual migration approach |

Remember: Most issues can be resolved by checking the configuration, using appropriate settings, and following the best practices outlined in the documentation. 