import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A frustum window specification for a camera view offset.
///
/// ```js
/// const view = { enabled: true, fullWidth: 1920, fullHeight: 1080, offsetX: 0, offsetY: 0, width: 1920, height: 1080 };
/// ```
///
/// ```swift
/// let view = CameraView(enabled: true, fullWidth: 1920, fullHeight: 1080, offsetX: 0, offsetY: 0, width: 1920, height: 1080)
/// ```
public struct CameraView: Sendable, Equatable, Hashable {
    /// Whether the view offset is applied.
    public var enabled: Bool

    /// The full width of the multiview setup.
    public var fullWidth: Float

    /// The full height of the multiview setup.
    public var fullHeight: Float

    /// The horizontal offset of the sub-camera.
    public var offsetX: Float

    /// The vertical offset of the sub-camera.
    public var offsetY: Float

    /// The width of the sub-camera.
    public var width: Float

    /// The height of the sub-camera.
    public var height: Float

    public init(
        enabled: Bool = true,
        fullWidth: Float = 1,
        fullHeight: Float = 1,
        offsetX: Float = 0,
        offsetY: Float = 0,
        width: Float = 1,
        height: Float = 1
    ) {
        self.enabled = enabled
        self.fullWidth = fullWidth
        self.fullHeight = fullHeight
        self.offsetX = offsetX
        self.offsetY = offsetY
        self.width = width
        self.height = height
    }

    func toDictionary() -> [String: Any] {
        [
            "enabled": enabled,
            "fullWidth": fullWidth,
            "fullHeight": fullHeight,
            "offsetX": offsetX,
            "offsetY": offsetY,
            "width": width,
            "height": height,
        ]
    }
}

/// Abstract base class for cameras.
///
/// Cameras inherit the scene graph behavior of `Object3D` and add view and
/// projection matrices. Use `PerspectiveCamera` or `OrthographicCamera` for
/// concrete projections.
///
/// ```js
/// const camera = new THREE.Camera();
/// camera.position.set( 0, 0, 10 );
/// ```
///
/// ```swift
/// let camera = Camera()
/// camera.position.set(0, 0, 10)
/// ```
@MainActor
@ThreeFlag("isCamera")
open class Camera: Object3D {
    /// The inverse of the camera's world matrix.
    public var matrixWorldInverse: Matrix4 = Matrix4()

    /// The camera's projection matrix.
    public var projectionMatrix: Matrix4 = Matrix4()

    /// The inverse of the camera's projection matrix.
    public var projectionMatrixInverse: Matrix4 = Matrix4()

    /// The coordinate system in which the camera is used.
    public var coordinateSystem: CoordinateSystem = WebGLCoordinateSystem

    /// Whether the camera uses a reversed depth buffer.
    public var reversedDepth: Bool = false

    open override var usesInvertedLookAt: Bool { true }

    public required init() {
        super.init()
        type = "Camera"
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? Camera {
            matrixWorldInverse.copy(source.matrixWorldInverse)
            projectionMatrix.copy(source.projectionMatrix)
            projectionMatrixInverse.copy(source.projectionMatrixInverse)
            coordinateSystem = source.coordinateSystem
            reversedDepth = source.reversedDepth
        }
        return self
    }

    @discardableResult
    open override func getWorldDirection(_ target: inout Vector3) -> Vector3 {
        super.getWorldDirection(&target)
        return target.negate()
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        super.updateMatrixWorld(force)
        updateMatrixWorldInverse()
    }

    open override func updateWorldMatrix(
        _ updateParents: Bool = false,
        _ updateChildren: Bool = false,
        force: Bool = false
    ) {
        super.updateWorldMatrix(updateParents, updateChildren, force: force)
        updateMatrixWorldInverse()
    }

    private func updateMatrixWorldInverse() {
        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3()
        matrixWorld.decompose(&position, &quaternion, &scale)
        if scale.x == 1 && scale.y == 1 && scale.z == 1 {
            matrixWorldInverse.copy(matrixWorld)
            matrixWorldInverse.invert()
        } else {
            var composed = Matrix4()
            composed.compose(position, quaternion, Vector3(1, 1, 1))
            composed.invert()
            matrixWorldInverse = composed
        }
    }
}

extension Camera: @MainActor CameraMatrixSource {}
