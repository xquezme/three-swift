#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import Metal
    import ThreeSnapshotTesting
    import ThreeHelpers
    import ThreeAnimation
    import ThreeAudio
    import ThreeControls
    import ThreeCurves
    import ThreeNodes
    import ThreeRenderMetal
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    /// An Objective-C compatible wrapper around a ThreeSwift scene graph object.
    @objc(TSWObject3D)
    public class TSWObject3D: NSObject {
        var object: Object3D

        public override init() {
            object = Object3D()
            super.init()
        }

        init(object: Object3D) {
            self.object = object
            super.init()
        }

        /// The object name.
        @objc public var name: String {
            get { object.name }
            set { object.name = newValue }
        }

        /// Whether the object is visible.
        @objc public var visible: Bool {
            get { object.visible }
            set { object.visible = newValue }
        }

        /// Sets the local position.
        @objc(setPositionX:y:z:)
        public func setPosition(x: Float, y: Float, z: Float) {
            object.position.set(x, y, z)
        }

        /// Sets the local Euler rotation in degrees.
        @objc(setRotationX:y:z:)
        public func setRotation(x: Float, y: Float, z: Float) {
            object.rotation.set(
                x * Float.pi / 180,
                y * Float.pi / 180,
                z * Float.pi / 180,
            )
        }

        /// Sets the local scale.
        @objc(setScaleX:y:z:)
        public func setScale(x: Float, y: Float, z: Float) {
            object.scale.set(x, y, z)
        }

        /// Adds a child object.
        @objc(addChild:)
        public func addChild(_ child: TSWObject3D) {
            object.add(child.object)
        }

        /// Removes a child object.
        @objc(removeChild:)
        public func removeChild(_ child: TSWObject3D) {
            object.remove(child.object)
        }

        /// Returns the animation clips attached to this object.
        @objc public func animationClips() -> [TSWAnimationClip] {
            object.animations(as: AnimationClip.self).map(TSWAnimationClip.init(clip:))
        }
    }

    /// An Objective-C compatible scene.
    @objc(TSWScene)
    public final class TSWScene: TSWObject3D {
        var scene: Scene { object as! Scene }

        public override init() {
            super.init(object: Scene())
        }

        init(scene: Scene) {
            super.init(object: scene)
        }

        /// Sets the background clear color from an RGB hex value.
        @objc public func setBackgroundHex(_ hex: UInt32) {
            scene.background = Color(Int(hex))
        }
    }

    /// An Objective-C compatible perspective camera.
    @objc(TSWPerspectiveCamera)
    public final class TSWPerspectiveCamera: TSWObject3D {
        var camera: PerspectiveCamera { object as! PerspectiveCamera }

        public override init() {
            super.init(object: PerspectiveCamera())
        }

        @objc public init(fov: Float, aspect: Float, near: Float, far: Float) {
            super.init(object: PerspectiveCamera(fov, aspect, near, far))
        }

        /// The camera vertical field of view in degrees.
        @objc public var fov: Float {
            get { camera.fov }
            set {
                camera.fov = newValue
                camera.updateProjectionMatrix()
            }
        }

        /// The camera aspect ratio.
        @objc public var aspect: Float {
            get { camera.aspect }
            set {
                camera.aspect = newValue
                camera.updateProjectionMatrix()
            }
        }

        /// The near clipping plane.
        @objc public var near: Float {
            get { camera.near }
            set {
                camera.near = newValue
                camera.updateProjectionMatrix()
            }
        }

        /// The far clipping plane.
        @objc public var far: Float {
            get { camera.far }
            set {
                camera.far = newValue
                camera.updateProjectionMatrix()
            }
        }

        /// Looks at a point in world space.
        @objc(lookAtX:y:z:)
        public func lookAt(x: Float, y: Float, z: Float) {
            camera.lookAt(x, y, z)
        }
    }

    /// An Objective-C compatible buffer geometry wrapper.
    @objc(TSWGeometry)
    public class TSWGeometry: NSObject {
        let geometry: BufferGeometry

        public override init() {
            geometry = BufferGeometry()
            super.init()
        }

        init(geometry: BufferGeometry) {
            self.geometry = geometry
            super.init()
        }
    }

    /// An Objective-C compatible box geometry.
    @objc(TSWBoxGeometry)
    public final class TSWBoxGeometry: TSWGeometry {
        public override init() {
            super.init(geometry: BoxGeometry())
        }

        @objc public init(width: Float, height: Float, depth: Float) {
            super.init(geometry: BoxGeometry(width, height, depth))
        }
    }

    /// An Objective-C compatible sphere geometry.
    @objc(TSWSphereGeometry)
    public final class TSWSphereGeometry: TSWGeometry {
        public override init() {
            super.init(geometry: SphereGeometry())
        }

        @objc public init(radius: Float, widthSegments: Int, heightSegments: Int) {
            super.init(geometry: SphereGeometry(radius, Float(widthSegments), Float(heightSegments)))
        }
    }

    /// An Objective-C compatible material wrapper.
    @objc(TSWMaterial)
    public class TSWMaterial: NSObject {
        let material: Material

        public override init() {
            material = Material()
            super.init()
        }

        init(material: Material) {
            self.material = material
            super.init()
        }
    }

    /// An Objective-C compatible standard PBR material.
    @objc(TSWMeshStandardMaterial)
    public final class TSWMeshStandardMaterial: TSWMaterial {
        public override init() {
            super.init(material: MeshStandardMaterial())
        }

        @objc public init(colorHex: UInt32, metalness: Float, roughness: Float) {
            super.init(
                material: MeshStandardMaterial(
                    parameters: .init(
                        color: Int(colorHex),
                        roughness: roughness,
                        metalness: metalness,
                    )
                )
            )
        }
    }

    /// An Objective-C compatible unlit material.
    @objc(TSWMeshBasicMaterial)
    public final class TSWMeshBasicMaterial: TSWMaterial {
        public override init() {
            super.init(material: MeshBasicMaterial())
        }

        @objc public init(colorHex: UInt32) {
            super.init(material: MeshBasicMaterial(parameters: .init(color: Int(colorHex))))
        }
    }

    /// An Objective-C compatible mesh.
    @objc(TSWMesh)
    public final class TSWMesh: TSWObject3D {
        var mesh: Mesh { object as! Mesh }

        public override init() {
            super.init(object: Mesh())
        }

        @objc public init(geometry: TSWGeometry, material: TSWMaterial) {
            super.init(object: Mesh(geometry.geometry, material.material))
        }

        init(mesh: Mesh) {
            super.init(object: mesh)
        }
    }

    /// An Objective-C compatible skinned mesh.
    @objc(TSWSkinnedMesh)
    public final class TSWSkinnedMesh: TSWObject3D {
        var skinned: SkinnedMesh { object as! SkinnedMesh }

        public override init() {
            super.init(object: SkinnedMesh())
        }

        init(object: SkinnedMesh) {
            super.init(object: object)
        }

        @objc public var skeleton: TSWSkeleton {
            get { TSWSkeleton(skeleton: skinned.skeleton) }
            set { skinned.skeleton = newValue.skeleton }
        }
    }

    /// An Objective-C compatible ambient light.
    @objc(TSWAmbientLight)
    public final class TSWAmbientLight: TSWObject3D {
        public override init() {
            super.init(object: AmbientLight())
        }

        @objc public init(colorHex: UInt32, intensity: Float) {
            super.init(object: AmbientLight(Int(colorHex), intensity))
        }
    }

    /// An Objective-C compatible directional light.
    @objc(TSWDirectionalLight)
    public final class TSWDirectionalLight: TSWObject3D {
        public override init() {
            super.init(object: DirectionalLight())
        }

        @objc public init(colorHex: UInt32, intensity: Float) {
            super.init(object: DirectionalLight(Int(colorHex), intensity))
        }
    }

    /// An Objective-C compatible point light.
    @objc(TSWPointLight)
    public final class TSWPointLight: TSWObject3D {
        public override init() {
            super.init(object: PointLight())
        }

        @objc public init(colorHex: UInt32, intensity: Float, distance: Float, decay: Float) {
            super.init(object: PointLight(Int(colorHex), intensity, distance, decay))
        }
    }

    /// An Objective-C compatible live Metal view and render host.
    @objc(TSWMetalHost)
    @MainActor
    public final class TSWMetalHost: NSObject {
        private let host: MetalRenderHost?
        var mirrorHost: MetalRenderHost? { host }
        /// The error that prevented host creation, if any.
        @objc public private(set) var errorDescription: String?

        @objc public init(frame: CGRect) {
            guard let device = MTLCreateSystemDefaultDevice() else {
                host = nil
                errorDescription = "TSWMetalHost: no Metal device is available."
                super.init()
                return
            }
            let view = PlatformMetalView(frame: frame, device: device)
            do {
                host = try MetalRenderHost(view: view, parameters: .init(antialias: true))
            } catch {
                host = nil
                errorDescription = String(describing: error)
            }
            super.init()
        }

        /// The platform view hosting the Metal drawable, exposed as an ObjC object.
        @objc public var metalView: AnyObject? {
            host?.view
        }

        /// Sets the rendered scene.
        @objc(setScene:)
        public func setScene(_ scene: TSWScene) {
            host?.scene = scene.scene
        }

        /// Sets the rendered camera.
        @objc(setCamera:)
        public func setCamera(_ camera: TSWPerspectiveCamera) {
            host?.camera = camera.camera
        }

        /// Called once per frame with the frame timestamp.
        @objc public var onFrame: ((Double) -> Void)? {
            get { host?.onFrame }
            set { host?.onFrame = newValue }
        }

        /// Starts the render loop.
        @objc public func start() {
            host?.start()
        }

        /// Stops the render loop.
        @objc public func stop() {
            host?.stop()
        }

        /// Releases renderer resources.
        @objc public func dispose() {
            host?.dispose()
        }
    }

    /// An Objective-C compatible offscreen Metal renderer for snapshots and tests.
    @objc(TSWOffscreenRenderer)
    public final class TSWOffscreenRenderer: NSObject {
        let renderer: MetalRenderer?
        private let target: MetalRenderTarget?
        /// The error that prevented renderer creation, if any.
        @objc public private(set) var errorDescription: String?

        @objc public init(width: Int, height: Int) {
            do {
                let renderer = try MetalRenderer(
                    offscreenWidth: width,
                    offscreenHeight: height,
                    parameters: .init(antialias: true),
                )
                let target = try MetalRenderTarget(width: width, height: height, sampleCount: 4)
                renderer.setRenderTarget(target)
                self.renderer = renderer
                self.target = target
            } catch {
                self.renderer = nil
                self.target = nil
                errorDescription = String(describing: error)
            }
            super.init()
        }

        /// Renders a scene and camera into the offscreen target.
        @objc(renderScene:camera:)
        func render(_ scene: TSWScene, camera: TSWPerspectiveCamera) -> Bool {
            guard let renderer else { return false }
            renderer.render(scene.scene, camera.camera)
            return true
        }

        /// Writes the current offscreen target to a PNG file.
        @objc(writePNGToPath:)
        func writePNG(toPath path: String) -> Bool {
            guard let renderer, let target else { return false }
            do {
                let readback = try renderer.readRenderTargetPixels(target)
                let bitmap = SnapshotBitmap(
                    width: readback.width,
                    height: readback.height,
                    pixels: readback.pixels,
                )
                let data = try SnapshotPNG.encode(bitmap)
                let url = URL(fileURLWithPath: path)
                try FileManager.default.createDirectory(
                    at: url.deletingLastPathComponent(),
                    withIntermediateDirectories: true,
                )
                try data.write(to: url, options: .atomic)
                return true
            } catch {
                errorDescription = String(describing: error)
                return false
            }
        }

        /// Renders a scene and camera and writes the result to a PNG file.
        @objc(renderPNGScene:camera:toPath:)
        @discardableResult
        public func renderPNG(_ scene: TSWScene, camera: TSWPerspectiveCamera, toPath path: String) -> Bool {
            guard render(scene, camera: camera) else { return false }
            return writePNG(toPath: path)
        }
    }
#endif
