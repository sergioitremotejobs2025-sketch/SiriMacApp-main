import Foundation
import SwiftUI

// MARK: - Dependency Lifetime

/// Dependency lifetime enumeration
public enum DependencyLifetime: String, CaseIterable {
    case singleton = "singleton"
    case transient = "transient"
    case scoped = "scoped"
}

// MARK: - Container Configuration

/// Configuration for the dependency injection container
public struct ContainerConfiguration: Equatable {
    public let enableCircularDependencyDetection: Bool
    public let enableLazyInitialization: Bool
    public let maxRecursionDepth: Int
    public let enableServiceValidation: Bool
    
    public init(
        enableCircularDependencyDetection: Bool = true,
        enableLazyInitialization: Bool = true,
        maxRecursionDepth: Int = 10,
        enableServiceValidation: Bool = true
    ) {
        self.enableCircularDependencyDetection = enableCircularDependencyDetection
        self.enableLazyInitialization = enableLazyInitialization
        self.maxRecursionDepth = maxRecursionDepth
        self.enableServiceValidation = enableServiceValidation
    }
}

// MARK: - Dependency Registration

/// Dependency registration information
fileprivate struct DependencyRegistration {
    let lifetime: DependencyLifetime
    let factory: () -> Any
    let instance: Any?
    let isResolved: Bool
    
    init(lifetime: DependencyLifetime, factory: @escaping () -> Any, instance: Any? = nil) {
        self.lifetime = lifetime
        self.factory = factory
        self.instance = instance
        self.isResolved = false
    }
    
    init(lifetime: DependencyLifetime, instance: Any) {
        self.lifetime = lifetime
        self.factory = { instance }
        self.instance = instance
        self.isResolved = true
    }
}

// MARK: - Dependency Injection Container

/// Comprehensive dependency injection container with support for different lifetimes
public class DependencyInjectionContainer: ObservableObject {
    
    // MARK: - Properties
    
    public let configuration: ContainerConfiguration
    private var registrations: [String: DependencyRegistration] = [:]
    private var singletonInstances: [String: Any] = [:]
    private var scopedInstances: [String: [String: Any]] = [:]
    private var resolutionStack: [String] = []
    private let lock = NSLock()
    
    // MARK: - Initialization
    
    public init(configuration: ContainerConfiguration = ContainerConfiguration()) {
        self.configuration = configuration
    }
    
    // MARK: - Dependency Registration
    
    /// Register a dependency with singleton lifetime
    public func register<T>(_ type: T.Type, as lifetime: DependencyLifetime, implementation: T) {
        let key = String(describing: type)
        
        lock.lock()
        defer { lock.unlock() }
        
        let registration = DependencyRegistration(lifetime: lifetime, instance: implementation)
        registrations[key] = registration
        
        if lifetime == .singleton {
            singletonInstances[key] = implementation
        }
    }
    
    /// Register a dependency with factory closure
    public func register<T>(_ type: T.Type, as lifetime: DependencyLifetime, factory: @escaping () -> T) {
        let key = String(describing: type)
        
        lock.lock()
        defer { lock.unlock() }
        
        let registration = DependencyRegistration(lifetime: lifetime, factory: { factory() })
        registrations[key] = registration
    }
    
    /// Register a dependency with factory closure that can access the container
    public func register<T>(_ type: T.Type, as lifetime: DependencyLifetime, factory: @escaping (DependencyInjectionContainer) -> T) {
        let key = String(describing: type)
        
        lock.lock()
        defer { lock.unlock() }
        
        let registration = DependencyRegistration(lifetime: lifetime, factory: { factory(self) })
        registrations[key] = registration
    }
    
    // MARK: - Dependency Resolution
    
    /// Resolve a dependency
    public func resolve<T>(_ type: T.Type) -> T? {
        let key = String(describing: type)
        
        lock.lock()
        defer { lock.unlock() }
        
        // Check for circular dependencies
        if configuration.enableCircularDependencyDetection {
            if resolutionStack.contains(key) {
                print("⚠️ Circular dependency detected for: \(key)")
                return nil
            }
        }
        
        // Check recursion depth
        if resolutionStack.count >= configuration.maxRecursionDepth {
            print("⚠️ Maximum recursion depth reached for: \(key)")
            return nil
        }
        
        guard let registration = registrations[key] else {
            return nil
        }
        
        // Add to resolution stack
        resolutionStack.append(key)
        defer { resolutionStack.removeLast() }
        
        switch registration.lifetime {
        case .singleton:
            return resolveSingleton(key: key, registration: registration)
        case .transient:
            return resolveTransient(registration: registration)
        case .scoped:
            return resolveScoped(key: key, registration: registration)
        }
    }
    
    // MARK: - Private Resolution Methods
    
    private func resolveSingleton<T>(key: String, registration: DependencyRegistration) -> T? {
        // Return existing instance if available
        if let existingInstance = singletonInstances[key] {
            return existingInstance as? T
        }
        
        // Create new instance
        let instance = registration.factory()
        singletonInstances[key] = instance
        return instance as? T
    }
    
    private func resolveTransient<T>(registration: DependencyRegistration) -> T? {
        // Always create new instance
        let instance = registration.factory()
        return instance as? T
    }
    
    private func resolveScoped<T>(key: String, registration: DependencyRegistration) -> T? {
        // For root container, treat scoped as transient
        let instance = registration.factory()
        return instance as? T
    }
    
    // MARK: - Scope Management
    
    /// Create a new scope for scoped dependencies
    public func createScope() -> DependencyScope {
        return DependencyScope(container: self)
    }
    
    // MARK: - Container Management
    
    /// Clear all registrations and instances
    public func clear() {
        lock.lock()
        defer { lock.unlock() }
        
        registrations.removeAll()
        singletonInstances.removeAll()
        scopedInstances.removeAll()
        resolutionStack.removeAll()
    }
    
    /// Check if a dependency is registered
    public func isRegistered<T>(_ type: T.Type) -> Bool {
        let key = String(describing: type)
        
        lock.lock()
        defer { lock.unlock() }
        
        return registrations[key] != nil
    }
    
    /// Get all registered dependency keys
    public func getRegisteredKeys() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        
        return Array(registrations.keys)
    }
    
    /// Get dependency information
    public func getDependencyInfo<T>(_ type: T.Type) -> (lifetime: DependencyLifetime, isResolved: Bool)? {
        let key = String(describing: type)
        
        lock.lock()
        defer { lock.unlock() }
        
        guard let registration = registrations[key] else {
            return nil
        }
        
        return (lifetime: registration.lifetime, isResolved: registration.isResolved)
    }
}

// MARK: - Dependency Scope

/// Scope for managing scoped dependencies
public class DependencyScope: ObservableObject {
    
    // MARK: - Properties
    
    private weak var container: DependencyInjectionContainer?
    private var scopedInstances: [String: Any] = [:]
    private let lock = NSLock()
    
    // MARK: - Initialization
    
    init(container: DependencyInjectionContainer) {
        self.container = container
    }
    
    // MARK: - Dependency Resolution
    
    /// Resolve a dependency within this scope
    public func resolve<T>(_ type: T.Type) -> T? {
        let key = String(describing: type)
        
        lock.lock()
        defer { lock.unlock() }
        
        guard let container = container else {
            return nil
        }
        
        // Check if we have a scoped instance
        if let scopedInstance = scopedInstances[key] {
            return scopedInstance as? T
        }
        
        // Check if the dependency is registered as scoped
        guard let dependencyInfo = container.getDependencyInfo(type),
              dependencyInfo.lifetime == .scoped else {
            // Fall back to container resolution
            return container.resolve(type)
        }
        
        // For scoped dependencies, we need to create a new instance
        // Since we can't access the factory directly, we'll use the container's resolve method
        // and cache the result in our scope
        let instance = container.resolve(type)
        if let instance = instance {
            scopedInstances[key] = instance
        }
        return instance
    }
    
    // MARK: - Scope Management
    
    /// Dispose this scope and all its instances
    public func dispose() {
        lock.lock()
        defer { lock.unlock() }
        
        scopedInstances.removeAll()
        container = nil
    }
    
    /// Check if the scope is disposed
    public var isDisposed: Bool {
        lock.lock()
        defer { lock.unlock() }
        
        return container == nil
    }
}

// MARK: - Container Extensions

extension DependencyInjectionContainer {
    
    /// Access to registrations for testing purposes
    fileprivate var testRegistrations: [String: DependencyRegistration] {
        lock.lock()
        defer { lock.unlock() }
        return self.registrations
    }
    
    /// Access to singleton instances for testing purposes
    fileprivate var testSingletonInstances: [String: Any] {
        lock.lock()
        defer { lock.unlock() }
        return self.singletonInstances
    }
    
    /// Access to scoped instances for testing purposes
    fileprivate var testScopedInstances: [String: [String: Any]] {
        lock.lock()
        defer { lock.unlock() }
        return self.scopedInstances
    }
}

// MARK: - Convenience Extensions

extension DependencyInjectionContainer {
    
    /// Register a dependency as singleton with default configuration
    public func registerSingleton<T>(_ type: T.Type, implementation: T) {
        register(type, as: .singleton, implementation: implementation)
    }
    
    /// Register a dependency as transient with default configuration
    public func registerTransient<T>(_ type: T.Type, factory: @escaping () -> T) {
        register(type, as: .transient, factory: factory)
    }
    
    /// Register a dependency as scoped with default configuration
    public func registerScoped<T>(_ type: T.Type, factory: @escaping () -> T) {
        register(type, as: .scoped, factory: factory)
    }
    
    /// Register a dependency as singleton with factory
    public func registerSingleton<T>(_ type: T.Type, factory: @escaping () -> T) {
        register(type, as: .singleton, factory: factory)
    }
}

// MARK: - Service Locator Pattern

/// Service locator for easy access to the container
@MainActor
public class ServiceLocator {
    
    // MARK: - Properties
    
    public static let shared = ServiceLocator()
    private var container: DependencyInjectionContainer?
    
    // MARK: - Initialization
    
    private init() {}
    
    // MARK: - Container Management
    
    /// Set the container instance
    public func setContainer(_ container: DependencyInjectionContainer) {
        self.container = container
    }
    
    /// Get the container instance
    public func getContainer() -> DependencyInjectionContainer? {
        return container
    }
    
    /// Resolve a dependency using the service locator
    public func resolve<T>(_ type: T.Type) -> T? {
        return container?.resolve(type)
    }
    
    /// Check if a dependency is registered
    public func isRegistered<T>(_ type: T.Type) -> Bool {
        return container?.isRegistered(type) ?? false
    }
}

// MARK: - Result Types

/// Result of dependency resolution
public struct DependencyResolutionResult<T> {
    public let success: Bool
    public let value: T?
    public let error: DependencyError?
    
    public init(success: Bool, value: T? = nil, error: DependencyError? = nil) {
        self.success = success
        self.value = value
        self.error = error
    }
}

/// Dependency-related errors
public enum DependencyError: Error, LocalizedError, Equatable {
    case dependencyNotFound
    case circularDependency
    case maxRecursionDepthExceeded
    case invalidFactory
    case scopeDisposed
    
    public var errorDescription: String? {
        switch self {
        case .dependencyNotFound:
            return "Dependency not found"
        case .circularDependency:
            return "Circular dependency detected"
        case .maxRecursionDepthExceeded:
            return "Maximum recursion depth exceeded"
        case .invalidFactory:
            return "Invalid factory closure"
        case .scopeDisposed:
            return "Scope has been disposed"
        }
    }
}

// MARK: - Validation Support

extension DependencyInjectionContainer {
    
    /// Validate all registered dependencies
    public func validateDependencies() -> [DependencyValidationResult] {
        var results: [DependencyValidationResult] = []
        
        lock.lock()
        defer { lock.unlock() }
        
        for (key, registration) in registrations {
            let result = validateDependency(key: key, registration: registration)
            results.append(result)
        }
        
        return results
    }
    
    private func validateDependency(key: String, registration: DependencyRegistration) -> DependencyValidationResult {
        // Basic validation - in a real implementation, you might check for:
        // - Required dependencies
        // - Interface conformance
        // - Factory closure validity
        
        let isValid = true // Placeholder for actual validation logic
        let issues: [String] = [] // Placeholder for actual issues
        
        return DependencyValidationResult(
            dependencyKey: key,
            isValid: isValid,
            issues: issues,
            lifetime: registration.lifetime
        )
    }
}

/// Result of dependency validation
public struct DependencyValidationResult: Equatable {
    public let dependencyKey: String
    public let isValid: Bool
    public let issues: [String]
    public let lifetime: DependencyLifetime
    
    public init(dependencyKey: String, isValid: Bool, issues: [String], lifetime: DependencyLifetime) {
        self.dependencyKey = dependencyKey
        self.isValid = isValid
        self.issues = issues
        self.lifetime = lifetime
    }
}
