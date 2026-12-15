import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes
import ThreeTextures

@MainActor
@Suite("TSLTAAUtilsDepth")
struct TSLTAAUtilsDepthTests {
    @Test("Depth sampling and reprojection nodes build")
    func depthNodes() throws {
        let depth = DataTexture(TypedArray.uint8([UInt8](repeating: 255, count: 4)), 1, 1)
        let depthNode = TextureNode(depth, uvNode: UVNode())
        let current = depthNode.sampleCurrentDepth(
            ConstNode(float: 0.5).vec2(ConstNode(float: 0.5)),
            near: 0.1,
            far: 100,
        )
        let material = NodeMaterial()
        material.colorNode = try #require(current.values["closestDepth"]).vec3(
            try #require(current.values["farthestDepth"]),
            try #require(current.values["closestPositionTexel"]).x,
        )
        #expect(try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)

        let mat4 = Node.uniform(Matrix4())
        let prev = depthNode.samplePreviousDepth(
            UVNode(),
            previousCameraProjectionMatrixInverse: mat4,
            previousCameraWorldMatrix: mat4,
            cameraWorldMatrixInverse: mat4,
            cameraNearFar: Vector2Node(0.1, 100),
        )
        let material2 = NodeMaterial()
        material2.colorNode = prev.vec3()
        #expect(try material2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).textures.count >= 1)
        #expect(
            taaCurrentDepthStructType.membersLayout.map(\.name) == [
                "closestDepth", "closestPositionTexel", "farthestDepth",
            ]
        )
    }
}
