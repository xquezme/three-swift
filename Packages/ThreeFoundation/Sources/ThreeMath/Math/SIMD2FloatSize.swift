import simd

/// A two-dimensional Float32 size or point stored as a SIMD vector.
///
/// ```js
/// const size = new THREE.Vector2( width, height );
/// ```
///
/// ```swift
/// let size = SIMD2<Float>(width: 320, height: 240)
/// ```
extension SIMD2 where Scalar == Float {
    /// Creates a vector from width and height values.
    public init(width: Float, height: Float) {
        self.init(width, height)
    }

    /// The horizontal component of the vector.
    public var width: Float {
        get { x }
        set { x = newValue }
    }

    /// The vertical component of the vector.
    public var height: Float {
        get { y }
        set { y = newValue }
    }
}
