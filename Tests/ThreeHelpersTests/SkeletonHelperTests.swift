import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

@MainActor
@Suite("SkeletonHelper")
struct SkeletonHelperTests {
    @Test("Extending")
    func extending() {
        let bone = Bone()
        let object = SkeletonHelper(bone)
        let base: LineSegments = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let bone = Bone()
        let object = SkeletonHelper(bone)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let bone = Bone()
        let object = SkeletonHelper(bone)
        #expect(object.type == "SkeletonHelper")
    }

    @Test("isSkeletonHelper")
    func isSkeletonHelper() {
        let bone = Bone()
        let object = SkeletonHelper(bone)
        #expect(object.isSkeletonHelper)
    }

    @Test("dispose")
    func dispose() {
        let bone = Bone()
        let object = SkeletonHelper(bone)
        object.dispose()
    }

    @Test("bones and defaults")
    func bonesAndDefaults() {
        let root = Bone()
        let child = Bone()
        root.add(child)
        let grandchild = Bone()
        child.add(grandchild)
        root.updateMatrixWorld(true)

        let helper = SkeletonHelper(root)
        #expect(helper.root === root)
        #expect(helper.bones.count == 3)
        #expect(helper.bones[0] === root)
        #expect(helper.bones[1] === child)
        #expect(helper.bones[2] === grandchild)
        #expect(!helper.matrixAutoUpdate)
        #expect(helper.matrix == root.matrixWorld)
        #expect(TestSupportSupport.geometryAttributeValues(helper.geometry, "position").count == 4 * 3)
        #expect(TestSupportSupport.geometryAttributeValues(helper.geometry, "color").count == 4 * 3)
        if let material = helper.material as? LineBasicMaterial {
            #expect(material.vertexColors)
            #expect(!material.depthTest)
            #expect(!material.depthWrite)
            #expect(!material.toneMapped)
            #expect(material.transparent)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
        let color1 = Color(0x0000ff)
        let color2 = Color(0x00ff00)
        let expectedColors = [
            color1.r, color1.g, color1.b, color2.r, color2.g, color2.b,
            color1.r, color1.g, color1.b, color2.r, color2.g, color2.b,
        ]
        TestSupportSupport.expectAttributeClose(
            TestSupportSupport.geometryAttributeValues(helper.geometry, "color"),
            expectedColors,
        )
    }

    @Test("updateMatrixWorld")
    func updateMatrixWorld() {
        let root = Bone()
        root.position.set(1, 0, 0)
        let child = Bone()
        child.position.set(2, 0, 0)
        root.add(child)
        root.updateMatrixWorld(true)

        let helper = SkeletonHelper(root)
        TestSupportSupport.expectAttributeClose(
            TestSupportSupport.geometryAttributeValues(helper.geometry, "position"),
            [
                0, 0, 0, 0, 0, 0,
            ],
        )

        helper.updateMatrixWorld()
        TestSupportSupport.expectAttributeClose(
            TestSupportSupport.geometryAttributeValues(helper.geometry, "position"),
            [
                2, 0, 0,
                0, 0, 0,
            ],
            tolerance: 1e-4,
        )

        child.position.set(0, 5, 0)
        root.rotation.z = .pi / 2
        root.updateMatrixWorld(true)
        helper.updateMatrixWorld()
        let positions = TestSupportSupport.geometryAttributeValues(helper.geometry, "position")
        TestSupportSupport.expectClose(
            Vector3(positions[0], positions[1], positions[2]),
            Vector3(0, 5, 0),
            tolerance: 1e-4,
        )
        TestSupportSupport.expectClose(
            Vector3(positions[3], positions[4], positions[5]),
            Vector3(0, 0, 0),
            tolerance: 1e-4,
        )
        #expect(helper.matrix == root.matrixWorld)
    }

    @Test("setColors")
    func setColors() {
        let root = Bone()
        let child = Bone()
        root.add(child)
        let helper = SkeletonHelper(root)
        let color1 = Color(0xff0000)
        let color2 = Color(0x0000ff)
        let result = helper.setColors(color1, color2)
        #expect(result === helper)
        TestSupportSupport.expectAttributeClose(
            TestSupportSupport.geometryAttributeValues(helper.geometry, "color"),
            [
                color1.r, color1.g, color1.b, color2.r, color2.g, color2.b,
            ],
        )
    }

    @Test("ignores non-bone hierarchy")
    func nonBoneHierarchy() {
        let group = Group()
        let bone = Bone()
        group.add(bone)
        let helper = SkeletonHelper(group)
        #expect(helper.bones.count == 1)
        #expect(helper.bones[0] === bone)
        #expect(TestSupportSupport.geometryAttributeValues(helper.geometry, "position").isEmpty)
    }
}
