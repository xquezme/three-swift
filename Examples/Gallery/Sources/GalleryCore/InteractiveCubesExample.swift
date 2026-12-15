import CoreGraphics
import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum InteractiveCubesExample {
    static func make(assetRoot: URL) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 70, aspect: 16.0 / 10.0, near: 0.1, far: 100)
            .position(x: 0, y: 0, z: 5)
        camera.lookAt(0, 0, 0)
        let light = Object3D.directionalLight(color: 0xffffff, intensity: 3)
            .position(x: 1, y: 1, z: 1)
        light.position.normalize()
        let geometry = BufferGeometry.box(width: 1, height: 1, depth: 1)
        var rand = LCG(seed: 31)
        var meshes: [Object3D] = []
        for _ in 0..<2000 {
            var randomColor = Color()
            randomColor.setRGB(Float(rand.next()), Float(rand.next()), Float(rand.next()), SRGBColorSpace)
            let x = Float(rand.next()) * 40 - 20
            let y = Float(rand.next()) * 40 - 20
            let z = Float(rand.next()) * 40 - 20
            let rotationX = Float(rand.next()) * 2 * Float.pi
            let rotationY = Float(rand.next()) * 2 * Float.pi
            let rotationZ = Float(rand.next()) * 2 * Float.pi
            let scaleX = Float(rand.next()) + 0.5
            let scaleY = Float(rand.next()) + 0.5
            let scaleZ = Float(rand.next()) + 0.5
            let object = Mesh(geometry: geometry) {
                .lambert(color: randomColor)
            }
            .position(x: x, y: y, z: z)
            .rotation(x: rotationX, y: rotationY, z: rotationZ)
            .scale(x: scaleX, y: scaleY, z: scaleZ)
            meshes.append(object)
        }
        let scene = Scene {
            light
            meshes
        }
        .background(Color(0xf0f0f0))
        return GalleryScene(
            scene: scene,
            camera: camera,
            animate: { _, _ in
                _ = meshes
            },
        )
    }
}
