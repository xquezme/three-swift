import Foundation
import Synchronization
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMacros
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

/// The default remote profile asset path for controller models.
public let XRControllerModelDefaultProfilesPath =
    "https://cdn.jsdelivr.net/npm/@webxr-input-profiles/assets@1.0/dist/profiles"
/// The default controller profile name.
public let XRControllerModelDefaultProfile = "generic-trigger"

@ThreeMemberwiseInit

/// Native motion controller state attached to a controller model.
public struct XRControllerMotionController: Sendable {
    /// The input source that created the controller.
    public let xrInputSource: WebXRInputSource
    /// The resolved profile name.
    public let profile: String
    /// The resolved model asset path.
    public let assetPath: String
}

private final class XRControllerConnectionState {
    private let lock = NSLock()
    private var nextId = 0
    private var scene: Object3D?

    func nextConnectionId() -> Int {
        lock.lock()
        defer { lock.unlock() }
        nextId += 1
        return nextId
    }

    func isCurrent(_ id: Int) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return id == nextId
    }

    func setScene(_ value: Object3D?) {
        lock.lock()
        defer { lock.unlock() }
        scene = value
    }

    func takeScene() -> Object3D? {
        lock.lock()
        defer { lock.unlock() }
        let current = scene
        scene = nil
        return current
    }
}

/// A controller model group with motion controller and environment map support.
public final class XRControllerModel: Group {
    /// The active motion controller, or `nil` when disconnected.
    public var motionController: XRControllerMotionController?
    /// The controller environment map.
    public var envMap: Texture?

    public required init() {
        super.init()
    }

    /// Sets the environment map on all mesh materials in the controller model.
    @discardableResult
    public func setEnvironmentMap(_ map: Texture?) -> XRControllerModel {
        if envMap === map { return self }
        envMap = map
        traverse { child in
            guard let mesh = child as? Mesh else { return }
            switch mesh.material {
            case let material as MeshLambertMaterial:
                material.envMap = map
                material.needsUpdate = true
            case let material as MeshPhongMaterial:
                material.envMap = map
                material.needsUpdate = true
            case let material as MeshStandardMaterial:
                material.envMap = map
                material.needsUpdate = true
            case let material as MeshPhysicalMaterial:
                material.envMap = map
                material.needsUpdate = true
            default: break
            }
        }
        return self
    }
}

/// Loads and manages XR controller models using native loaders.
public final class XRControllerModelFactory {
    /// The glTF loader used for default model loading.
    public var gltfLoader: GLTFLoader?
    /// The profile repository path.
    public var path: String = XRControllerModelDefaultProfilesPath
    /// A callback invoked when a controller model asset is loaded.
    public var onLoad: ((Object3D) -> Void)?
    /// An optional profile resolver override.
    public var profileResolver: ((WebXRInputSource, String) async throws -> (profile: String, assetPath: String))?
    /// An optional model loader override.
    public var modelLoader: ((String) async throws -> Object3D)?
    private var assetCache: [String: Object3D] = [:]

    public init(gltfLoader: GLTFLoader? = nil, onLoad: ((Object3D) -> Void)? = nil) {
        self.gltfLoader = gltfLoader
        self.onLoad = onLoad
        if self.gltfLoader == nil { self.gltfLoader = GLTFLoader() }
    }

    /// Sets the model repository path.
    @discardableResult
    public func setPath(_ path: String) -> XRControllerModelFactory {
        self.path = path
        return self
    }

    /// Creates a controller model that reacts to controller connection events.
    public func createControllerModel(controller: WebXRControllerSpace) -> XRControllerModel {
        let controllerModel = XRControllerModel()
        let state = XRControllerConnectionState()
        controller.addEventListener("connected") { [weak self] event in
            guard let self, let inputSource = event.value("data", as: WebXRInputSource.self) else { return }
            guard inputSource.targetRayMode == .trackedPointer, inputSource.hasGamepad, !inputSource.hasHand else {
                return
            }
            let id = state.nextConnectionId()
            nonisolated(unsafe) let factory = self
            nonisolated(unsafe) let model = controllerModel
            nonisolated(unsafe) let connectionState = state
            Task { @MainActor in
                do {
                    let resolved = try await factory.resolveProfile(inputSource)
                    guard connectionState.isCurrent(id) else { return }
                    model.motionController = XRControllerMotionController(
                        xrInputSource: inputSource,
                        profile: resolved.profile,
                        assetPath: resolved.assetPath,
                    )
                    let asset = try await factory.loadAsset(resolved.assetPath)
                    guard connectionState.isCurrent(id) else { return }
                    factory.assetCache[resolved.assetPath] = asset
                    let cloned = asset.clone(true)
                    connectionState.setScene(cloned)
                    model.add(cloned)
                    model.setEnvironmentMap(model.envMap)
                    factory.onLoad?(cloned)
                } catch {
                    // Missing profiles or assets leave the model empty.
                }
            }
        }
        controller.addEventListener("disconnected") { [weak controllerModel] _ in
            let id = state.nextConnectionId()
            nonisolated(unsafe) let model = controllerModel
            nonisolated(unsafe) let connectionState = state
            @MainActor func removeModel() {
                guard connectionState.isCurrent(id) else { return }
                model?.motionController = nil
                if let currentScene = connectionState.takeScene() {
                    model?.remove(currentScene)
                }
            }
            if Thread.isMainThread {
                MainActor.assumeIsolated { removeModel() }
            } else {
                Task { @MainActor in
                    removeModel()
                }
            }
        }
        return controllerModel
    }

    private func resolveProfile(_ inputSource: WebXRInputSource) async throws -> (profile: String, assetPath: String) {
        if let resolver = profileResolver {
            return try await resolver(inputSource, path)
        }
        let profile = inputSource.profile.isEmpty ? XRControllerModelDefaultProfile : inputSource.profile
        let hand = inputSource.handedness == .none ? "left" : inputSource.handedness.rawValue
        return (profile, "\(path)/\(profile)/\(hand)/model.glb")
    }

    private func loadAsset(_ assetUrl: String) async throws -> Object3D {
        if let cached = assetCache[assetUrl] { return cached }
        if let loader = modelLoader { return try await loader(assetUrl) }
        guard let gltfLoader else { throw XRControllerModelFactoryError.missingLoader }
        let gltf = try await gltfLoader.loadAsync(assetUrl)
        return gltf.scene
    }
}

/// Errors created by `XRControllerModelFactory`.
public enum XRControllerModelFactoryError: Error, Sendable {
    /// No model loader or glTF loader is available.
    case missingLoader
}
