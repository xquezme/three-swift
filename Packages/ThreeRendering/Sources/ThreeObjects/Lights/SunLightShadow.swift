import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

/// Two-cascade shadow configuration with an atlas layout for `SunLight`.
///
/// ```js
/// const shadow = new SunLightShadow();
/// shadow.updateMatrices( light, viewCamera );
/// ```
///
/// ```swift
/// let shadow = SunLightShadow()
/// shadow.updateMatrices(light: sun, viewCamera: camera)
/// ```
public final class SunLightShadow: DirectionalLightShadow {
    public let isSunLightShadow = true
    public static let cascadeCount = 2
    public static let cascadeFade: Float = 0.1

    public private(set) var cameras: [OrthographicCamera] = []
    public private(set) var matrices: [Matrix4] = []
    public private(set) var frustums: [Frustum] = []
    public private(set) var cascadeSplits: [Float] = [0, 0, 0]
    public private(set) var cascadeData: [Vector4] = []
    public private(set) var viewports: [Vector4] = []
    private let frameExtents = Vector2(2, 1)

    private var lightOrientationMatrix = Matrix4()
    private var viewToLightMatrix = Matrix4()
    private var lightDirection = Vector3()
    private var up = Vector3()
    private var center = Vector3()
    private var nearCorners = [Vector3(), Vector3(), Vector3(), Vector3()]
    private var farCorners = [Vector3(), Vector3(), Vector3(), Vector3()]
    private var cascadeCorners = (0..<8).map { _ in Vector3() }

    public required init() {
        super.init()
        mapSize.set(1024, 1024)
        for _ in 0..<Self.cascadeCount {
            cameras.append(OrthographicCamera())
            matrices.append(Matrix4())
            frustums.append(Frustum())
            cascadeData.append(Vector4())
            viewports.append(Vector4())
        }
    }

    public override func getCamera(_ viewportIndex: Int = 0) -> Camera {
        let index = Swift.max(0, Swift.min(cameras.count - 1, viewportIndex))
        return cameras[index]
    }

    public func getMatrix(_ cascadeIndex: Int = 0) -> Matrix4 {
        let index = Swift.max(0, Swift.min(matrices.count - 1, cascadeIndex))
        return matrices[index]
    }

    public func getFrustum(_ cascadeIndex: Int = 0) -> Frustum {
        let index = Swift.max(0, Swift.min(frustums.count - 1, cascadeIndex))
        return frustums[index]
    }

    public override func getViewportCount() -> Int { Self.cascadeCount }

    public override func getFrameExtents() -> Vector2 { frameExtents }

    public override func getViewport(_ viewportIndex: Int) -> Vector4? {
        guard viewportIndex >= 0, viewportIndex < viewports.count else { return nil }
        return viewports[viewportIndex]
    }

    public override func updateMatrices(_ light: Light) {
        super.updateMatrices(light)
    }

    /// Fits both cascade cameras to the view frustum and updates atlas viewports.
    public func updateMatrices(light: SunLight, viewCamera: Camera) {
        let insetX = Swift.min(0.25, (Foundation.ceil(radius) + 1) / mapSize.x)
        let insetY = Swift.min(0.25, (Foundation.ceil(radius) + 1) / mapSize.y)
        for index in 0..<Self.cascadeCount {
            viewports[index].set(Float(index) + insetX, insetY, 1 - 2 * insetX, 1 - 2 * insetY)
        }
        let resolutionX = mapSize.x * (1 - 2 * insetX)
        let resolutionY = mapSize.y * (1 - 2 * insetY)
        let resolution = Swift.min(resolutionX, resolutionY)

        let shadowCamera = camera
        let cameraNear: Float
        let viewFar: Float
        if let perspective = viewCamera as? PerspectiveCamera {
            cameraNear = perspective.near
            viewFar = perspective.far
        } else if let orthographic = viewCamera as? OrthographicCamera {
            cameraNear = orthographic.near
            viewFar = orthographic.far
        } else {
            cameraNear = 0.1
            viewFar = 1000
        }
        let shadowNearBase: Float
        if let orthographicShadow = shadowCamera as? OrthographicCamera {
            shadowNearBase = orthographicShadow.near
        } else if let perspectiveShadow = shadowCamera as? PerspectiveCamera {
            shadowNearBase = perspectiveShadow.near
            _ = perspectiveShadow
        } else {
            shadowNearBase = 0.5
        }
        let shadowFarBase: Float =
            (shadowCamera as? OrthographicCamera)?.far ?? (shadowCamera as? PerspectiveCamera)?.far ?? 500
        let cameraFar = Swift.max(cameraNear + 1e-6, Swift.min(shadowFarBase, viewFar))

        cascadeSplits[0] = cameraNear
        for index in 1..<Self.cascadeCount {
            let amount = Float(index) / Float(Self.cascadeCount)
            let uniform = cameraNear + (cameraFar - cameraNear) * amount
            let logarithmic = cameraNear > 0 ? cameraNear * Foundation.pow(cameraFar / cameraNear, amount) : uniform
            cascadeSplits[index] = (uniform + logarithmic) * 0.5
        }
        cascadeSplits[Self.cascadeCount] = cameraFar

        lightDirection.setFromMatrixPosition(light.matrixWorld)
        _ = lightDirection.negate()
        _ = lightDirection.normalize()
        up.set(0, 1, 0)
        if Swift.abs(up.dot(lightDirection)) > 0.99 {
            up.set(0, 0, 1)
        }
        center.set(0, 0, 0)
        _ = lightOrientationMatrix.lookAt(center, lightDirection, up)
        _ = viewToLightMatrix.copy(lightOrientationMatrix)
        _ = viewToLightMatrix.transpose()
        _ = viewToLightMatrix.multiply(viewCamera.matrixWorld)

        let zNear: Float =
            viewCamera.reversedDepth ? 1 : (viewCamera.coordinateSystem == CoordinateSystem.metal ? 0 : -1)
        let inverseProjectionMatrix = viewCamera.projectionMatrixInverse
        var globalMaxZ: Float = -.infinity
        for index in 0..<4 {
            let x: Float = (index == 0 || index == 1) ? 1 : -1
            let y: Float = (index == 0 || index == 3) ? 1 : -1
            _ = nearCorners[index].set(x, y, zNear)
            _ = nearCorners[index].applyMatrix4(inverseProjectionMatrix)
            _ = farCorners[index].copy(nearCorners[index])
            if viewCamera is PerspectiveCamera {
                _ = farCorners[index].multiplyScalar(cameraFar / cameraNear)
            } else {
                farCorners[index].set(nearCorners[index].x, nearCorners[index].y, -cameraFar)
            }
            _ = nearCorners[index].applyMatrix4(viewToLightMatrix)
            _ = farCorners[index].applyMatrix4(viewToLightMatrix)
            globalMaxZ = Swift.max(globalMaxZ, nearCorners[index].z, farCorners[index].z)
        }
        globalMaxZ += cameraFar
        let shadowNear = shadowNearBase

        for index in 0..<Self.cascadeCount {
            let cascadeNear = index == 0 ? cascadeSplits[0] : cascadeData[index - 1].z
            let cascadeFar = cascadeSplits[index + 1]
            let fadeStart = cascadeFar - Self.cascadeFade * (cascadeFar - cascadeSplits[index])
            cascadeData[index].set(index == 0 ? -1e10 : cascadeNear, cascadeFar, fadeStart, 0)

            let nearAlpha = (cascadeNear - cameraNear) / (cameraFar - cameraNear)
            let farAlpha = (cascadeFar - cameraNear) / (cameraFar - cameraNear)
            center.set(0, 0, 0)
            for corner in 0..<4 {
                _ = cascadeCorners[corner * 2].lerpVectors(
                    nearCorners[corner],
                    farCorners[corner],
                    nearAlpha,
                )
                _ = cascadeCorners[corner * 2 + 1].lerpVectors(
                    nearCorners[corner],
                    farCorners[corner],
                    farAlpha,
                )
                _ = center.add(cascadeCorners[corner * 2])
                _ = center.add(cascadeCorners[corner * 2 + 1])
            }
            _ = center.multiplyScalar(1 / 8)
            var radiusSq: Float = 0
            var minZ: Float = .infinity
            for corner in 0..<8 {
                radiusSq = Swift.max(radiusSq, cascadeCorners[corner].distanceToSquared(center))
                minZ = Swift.min(minZ, cascadeCorners[corner].z)
            }
            var cascadeRadius = Foundation.sqrt(radiusSq)
            if resolution > 1 {
                cascadeRadius /= 1 - 1 / resolution
                let texelSizeX = 2 * cascadeRadius / resolutionX
                let texelSizeY = 2 * cascadeRadius / resolutionY
                center.x = (center.x / texelSizeX).rounded() * texelSizeX
                center.y = (center.y / texelSizeY).rounded() * texelSizeY
            }
            center.z = globalMaxZ + shadowNear
            _ = center.applyMatrix4(lightOrientationMatrix)
            let cascadeCamera = cameras[index]
            cascadeCamera.position.copy(center)
            cascadeCamera.quaternion.setFromRotationMatrix(lightOrientationMatrix)
            cascadeCamera.left = -cascadeRadius
            cascadeCamera.right = cascadeRadius
            cascadeCamera.top = cascadeRadius
            cascadeCamera.bottom = -cascadeRadius
            cascadeCamera.near = shadowNear
            cascadeCamera.far = globalMaxZ - minZ + 2 * shadowNear
            cascadeCamera.coordinateSystem = shadowCamera.coordinateSystem
            cascadeCamera.reversedDepth = shadowCamera.reversedDepth
            cascadeCamera.updateProjectionMatrix()
            cascadeCamera.updateMatrixWorld()
            updateCascadeMatrix(cascadeCamera, index)
        }
    }

    private func updateCascadeMatrix(_ shadowCamera: Camera, _ index: Int) {
        var projectionScreen = Matrix4()
        _ = projectionScreen.multiplyMatrices(shadowCamera.projectionMatrix, shadowCamera.matrixWorldInverse)
        frustums[index].setFromProjectionMatrix(
            projectionScreen,
            shadowCamera.coordinateSystem,
            shadowCamera.reversedDepth,
        )
        let viewport = viewports[index]
        let scaleX = viewport.z / frameExtents.x
        let scaleY = viewport.w / frameExtents.y
        let offsetX = viewport.x / frameExtents.x
        let offsetY = viewport.y / frameExtents.y
        var matrix = Matrix4()
        if shadowCamera.coordinateSystem == CoordinateSystem.metal || shadowCamera.reversedDepth {
            matrix.set(
                0.5 * scaleX,
                0,
                0,
                0.5 * scaleX + offsetX,
                0,
                0.5 * scaleY,
                0,
                0.5 * scaleY + offsetY,
                0,
                0,
                1,
                0,
                0,
                0,
                0,
                1,
            )
        } else {
            matrix.set(
                0.5 * scaleX,
                0,
                0,
                0.5 * scaleX + offsetX,
                0,
                0.5 * scaleY,
                0,
                0.5 * scaleY + offsetY,
                0,
                0,
                0.5,
                0.5,
                0,
                0,
                0,
                1,
            )
        }
        _ = matrix.multiply(projectionScreen)
        _ = matrices[index].copy(matrix)
    }
}
