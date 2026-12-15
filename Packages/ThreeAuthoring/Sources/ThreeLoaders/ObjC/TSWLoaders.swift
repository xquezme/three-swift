#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    extension Error {
        fileprivate func tswNSError() -> NSError {
            NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: String(describing: self)])
        }
    }

    @objc(TSWTextureLoader)
    @MainActor
    public final class TSWTextureLoader: NSObject {
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWTexture) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let value: Texture = try await TextureLoader().loadAsync(url)
                    onLoad(TSWTexture(texture: value))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
    }

    @objc(TSWGLTFResult)
    public final class TSWGLTFResult: NSObject {
        let gltf: GLTF
        init(gltf: GLTF) {
            self.gltf = gltf
            super.init()
        }
        @objc public var scene: TSWGroup { TSWGroup(group: gltf.scene) }
        @objc public var sceneCount: Int { gltf.scenes.count }
        @objc(sceneAt:) public func scene(at index: Int) -> TSWGroup? {
            guard index >= 0, index < gltf.scenes.count else { return nil }
            return TSWGroup(group: gltf.scenes[index])
        }
        @objc public var animationCount: Int { gltf.animations.count }
        @objc(animationAt:) public func animation(at index: Int) -> TSWAnimationClip? {
            guard index >= 0, index < gltf.animations.count else { return nil }
            return TSWAnimationClip(clip: gltf.animations[index])
        }
        @objc public var cameraCount: Int { gltf.cameras.count }
    }

    @objc(TSWGLTFLoader)
    @MainActor
    public final class TSWGLTFLoader: NSObject {
        private let loader = GLTFLoader()
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWGLTFResult) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let gltf = try await loader.loadAsync(url)
                    onLoad(TSWGLTFResult(gltf: gltf))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
        @objc(parseData:path:onLoad:onError:)
        public func parseData(
            _ data: Data,
            path: String,
            onLoad: @escaping (TSWGLTFResult) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let gltf = try await loader.parseAsync(data, path)
                    onLoad(TSWGLTFResult(gltf: gltf))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
    }

    @objc(TSWOBJLoader)
    @MainActor
    public final class TSWOBJLoader: NSObject {
        private let loader = OBJLoader()
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
            Task { @MainActor in
                do {
                    let group: Group = try await loader.loadAsync(url)
                    onLoad(TSWGroup(group: group))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
        @objc(parseText:) public func parseText(_ text: String) -> TSWGroup {
            TSWGroup(group: loader.parse(text))
        }
        @objc(setMaterials:) public func setMaterials(_ creator: TSWMaterialCreator?) {
            loader.setMaterials(creator?.creator)
        }
    }

    @objc(TSWMaterialCreator)
    public final class TSWMaterialCreator: NSObject {
        let creator: MaterialCreator
        init(creator: MaterialCreator) {
            self.creator = creator
            super.init()
        }
        @objc public var materialCount: Int { creator.materialsArray.count }
        @objc(materialNamed:) public func material(named name: String) -> TSWMaterial? {
            creator.materials[name].map { TSWMaterial(material: $0) }
        }
    }

    @objc(TSWMTLLoader)
    @MainActor
    public final class TSWMTLLoader: NSObject {
        private let loader = MTLLoader()
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWMaterialCreator) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let creator: MaterialCreator = try await loader.loadAsync(url)
                    onLoad(TSWMaterialCreator(creator: creator))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
        @objc(parseText:path:) public func parseText(_ text: String, path: String) -> TSWMaterialCreator {
            TSWMaterialCreator(creator: loader.parse(text, path))
        }
    }

    @objc(TSWSTLLoader)
    @MainActor
    public final class TSWSTLLoader: NSObject {
        private let loader = STLLoader()
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWBufferGeometry) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let geometry: BufferGeometry = try await loader.loadAsync(url)
                    onLoad(TSWBufferGeometry(bufferGeometry: geometry))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
        @objc(parseData:) public func parseData(_ data: Data) -> TSWBufferGeometry? {
            (try? loader.parse(data)).map(TSWBufferGeometry.init(bufferGeometry:))
        }
        @objc(parseText:) public func parseText(_ text: String) -> TSWBufferGeometry? {
            (try? loader.parse(text)).map(TSWBufferGeometry.init(bufferGeometry:))
        }
    }

    @objc(TSWPLYLoader)
    @MainActor
    public final class TSWPLYLoader: NSObject {
        private let loader = PLYLoader()
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWBufferGeometry) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let geometry: BufferGeometry = try await loader.loadAsync(url)
                    onLoad(TSWBufferGeometry(bufferGeometry: geometry))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
        @objc(parseData:) public func parseData(_ data: Data) -> TSWBufferGeometry? {
            (try? loader.parse(data)).map(TSWBufferGeometry.init(bufferGeometry:))
        }
        @objc(parseText:) public func parseText(_ text: String) -> TSWBufferGeometry? {
            (try? loader.parse(text)).map(TSWBufferGeometry.init(bufferGeometry:))
        }
    }

    @objc(TSWFBXLoader)
    @MainActor
    public final class TSWFBXLoader: NSObject {
        private let loader = FBXLoader()
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
            Task { @MainActor in
                do {
                    let group = try await loader.loadAsync(url)
                    onLoad(TSWGroup(group: group))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
        @objc(parseData:path:) public func parseData(_ data: Data, path: String) -> TSWGroup? {
            (try? loader.parse(data, path)).map { TSWGroup(group: $0) }
        }
        @objc(parseText:path:) public func parseText(_ text: String, path: String) -> TSWGroup? {
            (try? loader.parse(text, path)).map { TSWGroup(group: $0) }
        }
    }

    @objc(TSWColladaResult)
    public final class TSWColladaResult: NSObject {
        let result: ColladaResult
        init(result: ColladaResult) {
            self.result = result
            super.init()
        }
        @objc public var scene: TSWGroup { TSWGroup(group: result.scene) }
        @objc public var animationCount: Int { result.animations.count }
        @objc(animationAt:) public func animation(at index: Int) -> TSWAnimationClip? {
            guard index >= 0, index < result.animations.count else { return nil }
            return TSWAnimationClip(clip: result.animations[index])
        }
    }

    @objc(TSWColladaLoader)
    @MainActor
    public final class TSWColladaLoader: NSObject {
        private let loader = ColladaLoader()
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWColladaResult) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let result = try await loader.loadAsync(url)
                    onLoad(TSWColladaResult(result: result))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
        @objc(parseText:path:) public func parseText(_ text: String, path: String) -> TSWColladaResult? {
            (try? loader.parse(text, path)).map(TSWColladaResult.init(result:))
        }
    }

    @objc(TSWDRACOLoader)
    public final class TSWDRACOLoader: NSObject {
        private let loader = DRACOLoader()
        @objc public override init() { super.init() }
        @objc(parseData:completion:) public func parseData(
            _ data: Data,
            completion: @escaping (TSWBufferGeometry?, NSError?) -> Void,
        ) {
            do {
                let geometry = try loader.parse(data)
                completion(TSWBufferGeometry(bufferGeometry: geometry), nil)
            } catch {
                completion(nil, (error).tswNSError())
            }
        }
    }

    @objc(TSWKTX2Loader)
    @MainActor
    public final class TSWKTX2Loader: NSObject {
        private let loader = KTX2Loader()
        @objc public override init() { super.init() }
        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWTexture) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let texture = try await loader.loadAsync(url)
                    onLoad(TSWTexture(texture: texture))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }
        @objc(parseData:completion:) public func parseData(
            _ data: Data,
            completion: @escaping (TSWTexture?, NSError?) -> Void,
        ) {
            do {
                let texture = try loader.parse(data)
                completion(TSWTexture(texture: texture), nil)
            } catch {
                completion(nil, (error).tswNSError())
            }
        }
    }

    @objc(TSWIESLoader)
    @MainActor
    public final class TSWIESLoader: NSObject {
        private let loader = IESLoader()

        @objc public override init() { super.init() }

        @objc public var type: Int {
            get { loader.type.rawValue }
            set {
                if let value = TextureDataType(rawValue: newValue) {
                    loader.type = value
                }
            }
        }

        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWDataTexture) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let texture: DataTexture = try await loader.loadAsync(url)
                    onLoad(TSWDataTexture(texture: texture))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }

        @objc(parseText:) public func parseText(_ text: String) -> TSWDataTexture {
            TSWDataTexture(texture: loader.parse(text))
        }

        @objc(parseData:) public func parseData(_ data: Data) -> TSWDataTexture? {
            guard let text = String(data: data, encoding: .utf8) else { return nil }
            return TSWDataTexture(texture: loader.parse(text))
        }
    }

    @objc(TSWBVHLoaderResult)
    public final class TSWBVHLoaderResult: NSObject {
        public let skeleton: TSWSkeleton
        public let clip: TSWAnimationClip

        init(result: BVHLoader.Result) {
            skeleton = TSWSkeleton(skeleton: result.skeleton)
            clip = TSWAnimationClip(clip: result.clip)
            super.init()
        }
    }

    @objc(TSWBVHLoader)
    @MainActor
    public final class TSWBVHLoader: NSObject {
        private let loader = BVHLoader()

        @objc public override init() { super.init() }

        @objc public var animateBonePositions: Bool {
            get { loader.animateBonePositions }
            set { loader.animateBonePositions = newValue }
        }

        @objc public var animateBoneRotations: Bool {
            get { loader.animateBoneRotations }
            set { loader.animateBoneRotations = newValue }
        }

        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWBVHLoaderResult) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let result: BVHLoader.Result = try await loader.loadAsync(url)
                    onLoad(TSWBVHLoaderResult(result: result))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }

        @objc(parseText:) public func parseText(_ text: String) -> TSWBVHLoaderResult {
            TSWBVHLoaderResult(result: loader.parse(text))
        }

        @objc(parseData:) public func parseData(_ data: Data) -> TSWBVHLoaderResult? {
            guard let text = String(data: data, encoding: .utf8) else { return nil }
            return TSWBVHLoaderResult(result: loader.parse(text))
        }
    }

    @objc(TSWKSPLATLoader)
    @MainActor
    public final class TSWKSPLATLoader: NSObject {
        private let loader = KSPLATLoader()

        @objc public override init() { super.init() }

        @objc(loadURL:onLoad:onError:)
        public func loadURL(
            _ url: String,
            onLoad: @escaping (TSWBufferGeometry) -> Void,
            onError: @escaping (NSError) -> Void,
        ) {
            Task { @MainActor in
                do {
                    let geometry: BufferGeometry = try await loader.loadAsync(url)
                    onLoad(TSWBufferGeometry(bufferGeometry: geometry))
                } catch {
                    onError((error).tswNSError())
                }
            }
        }

        @objc(parseData:) public func parseData(_ data: Data) -> TSWBufferGeometry? {
            (try? loader.parse(data)).map(TSWBufferGeometry.init(bufferGeometry:))
        }
    }
#endif
