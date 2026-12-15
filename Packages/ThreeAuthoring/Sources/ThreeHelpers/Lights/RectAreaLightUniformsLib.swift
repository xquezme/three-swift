import Foundation
import Synchronization
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeTextures

/// Initializes shared LTC textures for rect area light materials.
///
/// ```js
/// RectAreaLightUniformsLib.init();
/// ```
///
/// ```swift
/// RectAreaLightUniformsLib.initialize()
/// ```
public enum RectAreaLightUniformsLib: Sendable {
    private static let lock = Mutex(())
    nonisolated(unsafe) private static var float1: DataTexture?
    nonisolated(unsafe) private static var float2: DataTexture?
    nonisolated(unsafe) private static var half1: DataTexture?
    nonisolated(unsafe) private static var half2: DataTexture?

    public static var LTC_FLOAT_1: DataTexture? {
        get { lock.withLock { _ in float1 } }
        set { lock.withLock { _ in float1 = newValue } }
    }

    public static var LTC_FLOAT_2: DataTexture? {
        get { lock.withLock { _ in float2 } }
        set { lock.withLock { _ in float2 = newValue } }
    }

    public static var LTC_HALF_1: DataTexture? {
        get { lock.withLock { _ in half1 } }
        set { lock.withLock { _ in half1 = newValue } }
    }

    public static var LTC_HALF_2: DataTexture? {
        get { lock.withLock { _ in half2 } }
        set { lock.withLock { _ in half2 = newValue } }
    }

    /// Creates and caches the LTC texture set.
    public static func initialize() {
        let lib = RectAreaLightTexturesLib.initialize()
        lock.withLock { _ in
            float1 = lib.LTC_FLOAT_1
            float2 = lib.LTC_FLOAT_2
            half1 = lib.LTC_HALF_1
            half2 = lib.LTC_HALF_2
        }
    }
}
