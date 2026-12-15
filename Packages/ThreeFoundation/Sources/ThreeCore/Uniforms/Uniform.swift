import Foundation
import Synchronization
@_spi(ThreeSwiftInternal) import ThreeMath

/// A value that can be cloned when a `Uniform` is cloned.
///
/// ```js
/// const uniform = new THREE.Uniform( new THREE.Vector3( 1, 2, 3 ) );
/// const copy = uniform.clone();
/// ```
///
/// ```swift
/// let uniform = Uniform(Vector3(1, 2, 3))
/// let copy = uniform.clone()
/// ```
public protocol UniformValue {
    func cloneUniformValue() -> Self
}

extension Vector2: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Vector3: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Vector4: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Matrix2: UniformValue {
    public func cloneUniformValue() -> Self {
        var copy = Matrix2()
        copy.fromArray(elements)
        return copy
    }
}

extension Matrix3: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Matrix4: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Euler: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Quaternion: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Color: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Spherical: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

extension Cylindrical: UniformValue {
    public func cloneUniformValue() -> Self { clone() }
}

/// A global shader uniform value.
///
/// ```js
/// uniforms: {
///   time: { value: 1.0 },
///   resolution: new THREE.Uniform( new THREE.Vector2() )
/// };
/// ```
///
/// ```swift
/// let uniforms: [Uniform] = [
///     Uniform(1.0),
///     Uniform(Vector2())
/// ]
/// ```
public final class Uniform {
    private let lock = Mutex(())
    nonisolated(unsafe) private var storage: Any

    /// The uniform value.
    public var value: Any {
        get { lock.withLock { _ in storage } }
        set { lock.withLock { _ in storage = newValue } }
    }

    public init(_ value: Any) {
        storage = value
    }

    /// Returns the value when it matches the requested type.
    public func get<Value>(_ type: Value.Type = Value.self) -> Value? {
        lock.withLock { _ in storage as? Value }
    }

    /// Replaces the value with a typed value.
    @discardableResult
    public func set<Value>(_ newValue: Value) -> Self {
        lock.withLock { _ in storage = newValue }
        return self
    }

    /// Returns a new uniform with copied values from this instance.
    public func clone() -> Uniform {
        let current = lock.withLock { _ in storage }
        if let cloneable = current as? UniformValue {
            return Uniform(cloneable.cloneUniformValue())
        }
        return Uniform(current)
    }
}
