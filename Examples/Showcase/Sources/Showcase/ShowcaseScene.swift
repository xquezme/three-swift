import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeSnapshotTesting
import ThreeTextures

@MainActor
final class ShowcaseRig {
    let scene: Scene
    let camera: PerspectiveCamera
    let heroKnot: Object3D
    let halo: Object3D
    let coralOrb: Object3D
    let goldSolid: Object3D
    let pearl: Object3D

    init(
        scene: Scene,
        camera: PerspectiveCamera,
        heroKnot: Object3D,
        halo: Object3D,
        coralOrb: Object3D,
        goldSolid: Object3D,
        pearl: Object3D
    ) {
        self.scene = scene
        self.camera = camera
        self.heroKnot = heroKnot
        self.halo = halo
        self.coralOrb = coralOrb
        self.goldSolid = goldSolid
        self.pearl = pearl
    }

    func configureRenderer(_ renderer: MetalRenderer) {
        renderer.shadowMap.enabled = true
        renderer.shadowMap.type = .pcfSoft
        renderer.toneMapping = ACESFilmicToneMapping
        renderer.toneMappingExposure = 1.08
    }

    func animate(_ time: Double) {
        let t = Float(time)
        heroKnot.rotation.y = 0.62 + t * 0.28
        heroKnot.rotation.x = 0.32 + sin(t * 0.45) * 0.06
        halo.rotation.z = t * 0.06
        coralOrb.position.y = -0.32 + sin(t * 0.9) * 0.035
        goldSolid.rotation.y = 0.55 + t * 0.35
        goldSolid.rotation.x = 0.28 + sin(t * 0.6) * 0.08
        pearl.position.y = 1.02 + sin(t * 1.2 + 0.8) * 0.05
    }
}

@MainActor
enum ShowcaseScene {
    static let width = 1600
    static let height = 1000
    static let aspect = Float(width) / Float(height)

    static func build() -> ShowcaseRig {
        let scene = Scene()
        scene.background = makeBackdrop(width: 640, height: 400)

        let floor = Mesh(
            PlaneGeometry(30, 30),
            MeshStandardMaterial(parameters: .init(color: 0x131f35, roughness: 0.62, metalness: 0.2))
        )
        floor.rotation.x = -Float.pi / 2
        floor.position.y = -1.2
        floor.receiveShadow = true
        scene.add(floor)

        let dais = Mesh(
            CylinderGeometry(3.05, 3.2, 0.18, 128, 1, false),
            MeshStandardMaterial(parameters: .init(color: 0x2b3d5e, roughness: 0.42, metalness: 0.4))
        )
        dais.position.y = -1.11
        dais.receiveShadow = true
        dais.castShadow = true
        scene.add(dais)

        let outerRing = Mesh(
            RingGeometry(3.15, 3.185, 180),
            MeshBasicMaterial(parameters: .init(color: Color(0.1, 0.58, 0.85)))
        )
        outerRing.rotation.x = -Float.pi / 2
        outerRing.position.y = -1.195
        scene.add(outerRing)

        let halo = Mesh(
            TorusGeometry(2.34, 0.018, 12, 220),
            MeshBasicMaterial(parameters: .init(color: Color(0.14, 0.46, 0.78)))
        )
        halo.position.set(0, 0.32, -1.75)
        halo.rotation.set(0.12, -0.1, 0.18)
        scene.add(halo)

        let heroKnot = Mesh(
            TorusKnotGeometry(1.02, 0.31, 220, 32, 2, 3),
            MeshPhysicalMaterial(parameters: .init(
                color: 0x0f8fb8,
                roughness: 0.2,
                metalness: 0.55,
                emissive: Color(0.008, 0.06, 0.09),
                emissiveIntensity: 1.0,
                clearcoat: 1.0,
                clearcoatRoughness: 0.07,
                iridescence: 1.0,
                iridescenceIOR: 1.45,
                iridescenceThicknessMinimum: 140,
                iridescenceThicknessMaximum: 480
            ))
        )
        heroKnot.position.set(0, 0.36, 0.0)
        heroKnot.rotation.set(0.32, 0.62, 0.08)
        heroKnot.castShadow = true
        heroKnot.receiveShadow = true
        scene.add(heroKnot)

        let coralMaterial = MeshPhysicalMaterial(parameters: .init(
            color: 0xff5a3a,
            roughness: 0.24,
            metalness: 0.05,
            emissive: Color(0.05, 0.006, 0.003),
            emissiveIntensity: 1.0,
            clearcoat: 0.9,
            clearcoatRoughness: 0.1,
            sheen: 0.4,
            sheenColor: Color(1.0, 0.45, 0.25),
            sheenRoughness: 0.45
        ))
        let coralOrb = Mesh(SphereGeometry(0.68, 64, 40), coralMaterial)
        coralOrb.position.set(-1.68, -0.32, 0.78)
        coralOrb.castShadow = true
        coralOrb.receiveShadow = true
        scene.add(coralOrb)

        let goldSolid = Mesh(
            IcosahedronGeometry(0.64, 0),
            MeshPhysicalMaterial(parameters: .init(
                color: 0xffc24f,
                roughness: 0.3,
                metalness: 0.2,
                clearcoat: 0.5,
                clearcoatRoughness: 0.2
            ))
        )
        goldSolid.position.set(1.72, -0.38, 0.62)
        goldSolid.rotation.set(0.28, 0.55, 0.12)
        goldSolid.castShadow = true
        goldSolid.receiveShadow = true
        scene.add(goldSolid)

        let pearl = Mesh(
            SphereGeometry(0.27, 48, 32),
            MeshStandardMaterial(parameters: .init(
                color: 0xf0f6ff,
                roughness: 0.1,
                metalness: 0.35
            ))
        )
        pearl.position.set(1.44, 1.08, 0.96)
        pearl.castShadow = true
        scene.add(pearl)

        let cyanAccent = Mesh(
            SphereGeometry(0.13, 32, 20),
            MeshStandardMaterial(parameters: .init(
                color: 0x55d9ff,
                roughness: 0.2,
                metalness: 0.4,
                emissive: Color(0.05, 0.35, 0.55),
                emissiveIntensity: 1.0
            ))
        )
        cyanAccent.position.set(-2.28, 0.62, 0.82)
        cyanAccent.castShadow = true
        scene.add(cyanAccent)

        let amberAccent = Mesh(
            SphereGeometry(0.09, 24, 16),
            MeshBasicMaterial(parameters: .init(color: Color(1.0, 0.62, 0.24)))
        )
        amberAccent.position.set(2.02, 0.82, 0.2)
        scene.add(amberAccent)

        scene.add(AmbientLight(0xffffff, 0.2))
        scene.add(HemisphereLight(0x7fb2ff, 0x1a0d1f, 0.48))

        let key = DirectionalLight(0xfff1df, 3.6)
        key.position.set(4.6, 7.2, 5.4)
        key.castShadow = true
        key.shadow.mapSize.set(2048, 2048)
        scene.add(key)

        let rim = DirectionalLight(0x5eb4ff, 2.8)
        rim.position.set(-5.2, 3.6, -2.6)
        scene.add(rim)

        let rose = PointLight(0xff4d8d, 55, 16, 2)
        rose.position.set(-2.9, 1.55, 2.2)
        scene.add(rose)

        let warm = PointLight(0xffa64d, 45, 16, 2)
        warm.position.set(2.8, 1.05, 2.4)
        scene.add(warm)

        let camera = PerspectiveCamera(36, aspect, 0.1, 100)
        camera.position.set(0, 1.52, 8.55)
        camera.lookAt(0, 0.2, 0)

        return ShowcaseRig(
            scene: scene,
            camera: camera,
            heroKnot: heroKnot,
            halo: halo,
            coralOrb: coralOrb,
            goldSolid: goldSolid,
            pearl: pearl
        )
    }

    static func render(to url: URL) async throws {
        let renderer = try MetalRenderer(
            offscreenWidth: width,
            offscreenHeight: height,
            parameters: .init(antialias: true)
        )
        let rig = build()
        rig.configureRenderer(renderer)
        renderer.render(rig.scene, rig.camera)
        let readback = try await renderer.readPixels()
        let bitmap = SnapshotBitmap(
            width: readback.width,
            height: readback.height,
            pixels: readback.pixels
        )
        let data = try SnapshotPNG.encode(bitmap)
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: url, options: .atomic)
    }

    private static func makeBackdrop(width: Int, height: Int) -> Texture {
        var bytes = [UInt8]()
        bytes.reserveCapacity(width * height * 4)
        for y in 0..<height {
            let v = Float(y) / Float(max(1, height - 1))
            for x in 0..<width {
                let u = Float(x) / Float(max(1, width - 1))

                let dx = (u - 0.28) * 1.2
                let dy = (v - 0.7) * 1.0
                let cyanGlow = exp(-(dx * dx + dy * dy) * 5.5)

                let mx = (u - 0.8) * 1.15
                let my = (v - 0.28) * 1.0
                let violetGlow = exp(-(mx * mx + my * my) * 6.5)

                let hx = (u - 0.55) * 1.4
                let hy = (v - 0.47) * 1.2
                let horizonGlow = exp(-(hx * hx + hy * hy) * 9.0)

                let edgeX = (u - 0.5) * 2
                let edgeY = (v - 0.5) * 2
                let vignette = max(0.25, 1 - (edgeX * edgeX + edgeY * edgeY) * 0.32)

                var r = 0.016 + cyanGlow * 0.015 + violetGlow * 0.11 + horizonGlow * 0.10
                var g = 0.021 + cyanGlow * 0.16 + violetGlow * 0.022 + horizonGlow * 0.055
                var b = 0.052 + cyanGlow * 0.29 + violetGlow * 0.22 + horizonGlow * 0.035
                r *= vignette
                g *= vignette
                b *= vignette

                let grain = (sin(Float(x) * 12.9898 + Float(y) * 78.233) * 43758.5453)
                let noise = (grain - floor(grain) - 0.5) * 0.004
                bytes.append(UInt8(max(0, min(1, r + noise)) * 255))
                bytes.append(UInt8(max(0, min(1, g + noise)) * 255))
                bytes.append(UInt8(max(0, min(1, b + noise)) * 255))
                bytes.append(255)
            }
        }
        let texture = Texture(.data(Data(bytes), width: width, height: height))
        texture.colorSpace = SRGBColorSpace
        texture.minFilter = .linear
        texture.magFilter = .linear
        return texture
    }
}

enum ShowcaseError: Error {
    case noMetalDevice
}
