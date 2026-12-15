import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

/// A camera that renders a scene with a predefined array of sub-cameras.
///
/// ```js
/// const camera = new THREE.ArrayCamera( [ leftCamera, rightCamera ] );
/// scene.add( camera );
/// ```
///
/// ```swift
/// let camera = ArrayCamera([leftCamera, rightCamera])
/// scene.add(camera)
/// ```
@ThreeFlag("isArrayCamera")
open class ArrayCamera: PerspectiveCamera {
    /// Whether this camera is used with multiview rendering.
    public var isMultiViewCamera: Bool = false

    /// The perspective sub-cameras.
    public var cameras: [PerspectiveCamera] = []

    /// An alias for the perspective sub-cameras.
    public var subCameras: [PerspectiveCamera] {
        get { cameras }
        set { cameras = newValue }
    }

    /// Whether objects are frustum culled per sub-camera.
    public var perCameraFrustumCulled: Bool = false

    public required init() {
        super.init()
        type = .arrayCamera
    }

    /// Creates an array camera from the given sub-cameras.
    public convenience init(_ array: [PerspectiveCamera]) {
        self.init()
        cameras = array
    }
}

extension ArrayCamera: ArrayCameraSource {
    public var cameraSources: [any CameraMatrixSource] {
        cameras.map { $0 as any CameraMatrixSource }
    }
}
