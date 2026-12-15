import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeCore

private final class TestPerspectiveCamera: RaycasterCamera {
    let projectionMatrix: Matrix4
    let projectionMatrixInverse: Matrix4
    let matrixWorld: Matrix4 = Matrix4()
    let matrixWorldInverse: Matrix4 = Matrix4()
    let isPerspectiveCamera = true
    let isOrthographicCamera = false
    let type: Object3DType = .perspectiveCamera

    init(
        _ fov: Float,
        _ aspect: Float,
        _ near: Float,
        _ far: Float,
        coordinateSystem: CoordinateSystem = .standard,
        reversedDepth: Bool = false,
    ) {
        let top = near * tan(MathUtils.degToRad(0.5 * fov))
        let height = 2 * top
        let width = aspect * height
        let left = -0.5 * width

        var projection = Matrix4()
        projection.makePerspective(
            left,
            left + width,
            top,
            top - height,
            near,
            far,
            coordinateSystem,
            reversedDepth,
        )
        projectionMatrix = projection
        var inverse = projection
        inverse.invert()
        projectionMatrixInverse = inverse
    }
}

private final class TestOrthographicCamera: RaycasterCamera {
    let projectionMatrix: Matrix4
    let projectionMatrixInverse: Matrix4
    let matrixWorld: Matrix4 = Matrix4()
    let matrixWorldInverse: Matrix4 = Matrix4()
    let isPerspectiveCamera = false
    let isOrthographicCamera = true
    let type: Object3DType = .orthographicCamera

    init(
        _ left: Float,
        _ right: Float,
        _ top: Float,
        _ bottom: Float,
        _ near: Float,
        _ far: Float,
        coordinateSystem: CoordinateSystem = .standard,
        reversedDepth: Bool = false,
    ) {
        var projection = Matrix4()
        projection.makeOrthographic(
            left,
            right,
            top,
            bottom,
            near,
            far,
            coordinateSystem,
            reversedDepth,
        )
        projectionMatrix = projection
        var inverse = projection
        inverse.invert()
        projectionMatrixInverse = inverse
    }
}

private final class TestSphere: Object3D {
    let radius: Float

    required init() {
        radius = 1
        super.init()
        type = .mesh
    }

    init(radius: Float) {
        self.radius = radius
        super.init()
        type = .mesh
    }

    override func raycast(_ raycaster: Raycaster, _ intersects: inout [Raycaster.Intersection]) -> Bool {
        var center = Vector3()
        center.setFromMatrixPosition(matrixWorld)

        var offset = Vector3()
        offset.subVectors(raycaster.ray.origin, center)
        let direction = raycaster.ray.direction

        let b = offset.dot(direction)
        let c = offset.dot(offset) - radius * radius
        let discriminant = b * b - c
        if discriminant < 0 { return true }

        let root = discriminant.squareRoot()
        var t = -b - root
        if t < raycaster.near {
            t = -b + root
        }
        if t < raycaster.near || t > raycaster.far { return true }

        var point = Vector3()
        raycaster.ray.at(t, &point)
        var intersection = Raycaster.Intersection(distance: t, point: point, object: self)
        intersection.faceIndex = 0
        intersects.append(intersection)
        return true
    }
}

private final class TestThresholdObject: Object3D {
    enum Kind {
        case line
        case points
    }

    let kind: Kind
    let point: Vector3

    required init() {
        kind = .line
        point = Vector3(-2, 0, -5)
        super.init()
    }

    init(kind: Kind, point: Vector3) {
        self.kind = kind
        self.point = point
        super.init()
    }

    override func raycast(_ raycaster: Raycaster, _ intersects: inout [Raycaster.Intersection]) -> Bool {
        let threshold: Float
        switch kind {
        case .line:
            threshold = raycaster.params.Line.threshold
        case .points:
            threshold = raycaster.params.Points.threshold
        }

        let distance = raycaster.ray.distanceToPoint(point)
        if distance > threshold { return true }

        var intersection = Raycaster.Intersection(
            distance: max(0, point.z - raycaster.ray.origin.z),
            point: point,
            object: self,
        )
        intersection.distanceToRay = distance
        intersects.append(intersection)
        return true
    }
}

private final class TestBlockingObject: Object3D {
    required init() {
        super.init()
    }

    override func raycast(_ raycaster: Raycaster, _ intersects: inout [Raycaster.Intersection]) -> Bool {
        false
    }
}

private final class TestXRController: RaycasterXRController {
    let matrixWorld: Matrix4

    init(_ matrixWorld: Matrix4) {
        self.matrixWorld = matrixWorld
    }
}

@MainActor
@Suite("Raycaster")
struct RaycasterTests {
    @Test("Instancing")
    func instancing() {
        let object = Raycaster()
        #expect(object.ray.origin.equals(Vector3(0, 0, 0)))
        #expect(object.ray.direction.equals(Vector3(0, 0, -1)))
        #expect(object.near == 0)
        #expect(object.far == .infinity)
        #expect(object.camera == nil)
        #expect(object.layers.mask == 1)
        #expect(object.params.Line.threshold == 1)
        #expect(object.params.Points.threshold == 1)
    }

    @Test("set")
    func set() {
        var origin = Vector3(0, 0, 0)
        var direction = Vector3(0, 0, -1)
        let raycaster = Raycaster(origin.clone(), direction.clone())

        #expect(raycaster.ray.origin.equals(origin))
        #expect(raycaster.ray.direction.equals(direction))

        origin.set(1, 1, 1)
        direction.set(-1, 0, 0)
        raycaster.set(origin, direction)

        #expect(raycaster.ray.origin.equals(origin))
        #expect(raycaster.ray.direction.equals(direction))
    }

    @Test("setFromCamera (Perspective)")
    func setFromCameraPerspective() {
        let raycaster = Raycaster()
        let camera = TestPerspectiveCamera(90, 1, 1, 1000)

        raycaster.setFromCamera(Vector2(0, 0), camera)
        let rayDirection = raycaster.ray.direction
        #expect(rayDirection.x == 0 && rayDirection.y == 0 && rayDirection.z == -1)

        for xIndex in 0...20 {
            let x = Float(-1) + Float(xIndex) * 0.1
            for yIndex in 0...20 {
                let y = Float(-1) + Float(yIndex) * 0.1
                raycaster.setFromCamera(Vector2(x, y), camera)

                var refVector = Vector3(x, y, -1)
                refVector.normalize()
                let direction = raycaster.ray.direction
                #expect(abs(refVector.x - direction.x) <= 1e-4)
                #expect(abs(refVector.y - direction.y) <= 1e-4)
                #expect(abs(refVector.z - direction.z) <= 1e-4)
            }
        }
    }

    @Test("setFromCamera (Orthographic)")
    func setFromCameraOrthographic() {
        let raycaster = Raycaster()
        let camera = TestOrthographicCamera(-1, 1, 1, -1, 0, 1000)
        let expectedOrigin = Vector3(0, 0, 0)
        let expectedDirection = Vector3(0, 0, -1)

        raycaster.setFromCamera(Vector2(0, 0), camera)
        TestSupportSupport.expectClose(raycaster.ray.origin, expectedOrigin, tolerance: 0.0001)
        TestSupportSupport.expectClose(raycaster.ray.direction, expectedDirection, tolerance: 0.0001)
    }

    @Test("intersectObject")
    func intersectObject() {
        let raycaster = RaycasterTestsPrivateSupport.getRaycaster()
        let objectsToCheck = RaycasterTestsPrivateSupport.getObjectsToCheck()

        #expect(raycaster.intersectObject(objectsToCheck[0], recursive: false).count == 1)
        #expect(raycaster.intersectObject(objectsToCheck[0]).count == 3)

        let intersections = raycaster.intersectObject(objectsToCheck[0])
        for index in 0..<(intersections.count - 1) {
            #expect(intersections[index].distance <= intersections[index + 1].distance)
        }
    }

    @Test("intersectObjects")
    func intersectObjects() {
        let raycaster = RaycasterTestsPrivateSupport.getRaycaster()
        let objectsToCheck = RaycasterTestsPrivateSupport.getObjectsToCheck()

        #expect(raycaster.intersectObjects(objectsToCheck, recursive: false).count == 1)
        #expect(raycaster.intersectObjects(objectsToCheck).count == 3)

        let intersections = raycaster.intersectObjects(objectsToCheck)
        for index in 0..<(intersections.count - 1) {
            #expect(intersections[index].distance <= intersections[index + 1].distance)
        }
    }

    @Test("intersectObject (Perspective, WebGPU coordinate system)")
    func intersectPerspectiveWebGPU() {
        let camera = TestPerspectiveCamera(90, 1, 0.1, 100, coordinateSystem: .metal)

        let front = RaycasterTestsPrivateSupport.getSphere()
        front.position.set(0, 0, -5)
        front.updateMatrixWorld()

        let behind = RaycasterTestsPrivateSupport.getSphere()
        behind.position.set(0, 0, 5)
        behind.updateMatrixWorld()

        let raycaster = Raycaster()
        raycaster.setFromCamera(Vector2(0, 0), camera)

        #expect(raycaster.intersectObject(front).count == 1)
        #expect(raycaster.intersectObject(behind).count == 0)
    }

    @Test("intersectObject (Orthographic, WebGPU coordinate system)")
    func intersectOrthographicWebGPU() {
        let camera = TestOrthographicCamera(-1, 1, 1, -1, 0.1, 10, coordinateSystem: .metal)

        let front = RaycasterTestsPrivateSupport.getSphere()
        front.position.set(0, 0, -5)
        front.updateMatrixWorld()

        let behind = RaycasterTestsPrivateSupport.getSphere()
        behind.position.set(0, 0, 5)
        behind.updateMatrixWorld()

        let raycaster = Raycaster()
        raycaster.setFromCamera(Vector2(0, 0), camera)

        #expect(raycaster.intersectObject(front).count == 1)
        #expect(raycaster.intersectObject(behind).count == 0)
    }

    @Test("intersectObject (Perspective, reversed depth)")
    func intersectPerspectiveReversedDepth() {
        let camera = TestPerspectiveCamera(90, 1, 0.1, 100, reversedDepth: true)

        let front = RaycasterTestsPrivateSupport.getSphere()
        front.position.set(0, 0, -5)
        front.updateMatrixWorld()

        let behind = RaycasterTestsPrivateSupport.getSphere()
        behind.position.set(0, 0, 5)
        behind.updateMatrixWorld()

        let raycaster = Raycaster()
        raycaster.setFromCamera(Vector2(0, 0), camera)

        #expect(raycaster.intersectObject(front).count == 1)
        #expect(raycaster.intersectObject(behind).count == 0)
    }

    @Test("intersectObject (Orthographic, reversed depth)")
    func intersectOrthographicReversedDepth() {
        let camera = TestOrthographicCamera(-1, 1, 1, -1, 0.1, 10, reversedDepth: true)

        let front = RaycasterTestsPrivateSupport.getSphere()
        front.position.set(0, 0, -5)
        front.updateMatrixWorld()

        let behind = RaycasterTestsPrivateSupport.getSphere()
        behind.position.set(0, 0, 5)
        behind.updateMatrixWorld()

        let raycaster = Raycaster()
        raycaster.setFromCamera(Vector2(0, 0), camera)

        #expect(raycaster.intersectObject(front).count == 1)
        #expect(raycaster.intersectObject(behind).count == 0)
    }

    @Test("Line intersection threshold")
    func lineThreshold() {
        let raycaster = RaycasterTestsPrivateSupport.getRaycaster()
        let line = TestThresholdObject(kind: .line, point: Vector3(-2, 0, -5))

        raycaster.params.Line.threshold = 1.999
        #expect(raycaster.intersectObject(line).count == 0)

        raycaster.params.Line.threshold = 2.001
        #expect(raycaster.intersectObject(line).count == 1)
    }

    @Test("Points intersection threshold")
    func pointsThreshold() {
        let raycaster = RaycasterTestsPrivateSupport.getRaycaster()
        let points = TestThresholdObject(kind: .points, point: Vector3(-2, 0, -5))

        raycaster.params.Points.threshold = 1.999
        #expect(raycaster.intersectObject(points).count == 0)

        raycaster.params.Points.threshold = 2.001
        #expect(raycaster.intersectObject(points).count == 1)
    }

    @Test("layers filter intersections")
    func layersFilter() {
        let raycaster = RaycasterTestsPrivateSupport.getRaycaster()
        let sphere = RaycasterTestsPrivateSupport.getSphere()
        sphere.position.set(0, 0, -5)
        sphere.updateMatrixWorld()

        raycaster.layers.set(1)
        #expect(raycaster.intersectObject(sphere).count == 0)

        sphere.layers.enable(1)
        #expect(raycaster.intersectObject(sphere).count == 1)
    }

    @Test("raycast returning false stops descendants")
    func raycastPropagation() {
        let raycaster = RaycasterTestsPrivateSupport.getRaycaster()
        let parent = TestBlockingObject()
        let child = RaycasterTestsPrivateSupport.getSphere()
        child.position.set(0, 0, -5)
        parent.add(child)
        parent.updateMatrixWorld()

        #expect(raycaster.intersectObject(parent).isEmpty)
    }

    @Test("setFromXRController")
    func setFromXRController() {
        let raycaster = Raycaster()
        var matrix = Matrix4()
        matrix.makeTranslation(1, 2, 3)
        let controller = TestXRController(matrix)

        let returned = raycaster.setFromXRController(controller)
        #expect(returned === raycaster)
        TestSupportSupport.expectClose(raycaster.ray.origin, Vector3(1, 2, 3), tolerance: 0.001)
        TestSupportSupport.expectClose(raycaster.ray.direction, Vector3(0, 0, -1), tolerance: 0.001)
    }
}
private enum RaycasterTestsPrivateSupport {
    @MainActor
    static func getRaycaster() -> Raycaster {
        Raycaster(
            Vector3(0, 0, 0),
            Vector3(0, 0, -1),
            1,
            100,
        )
    }

    @MainActor
    static func getSphere() -> TestSphere {
        TestSphere(radius: 1)
    }

    @MainActor
    static func getObjectsToCheck() -> [Object3D] {
        var objects: [Object3D] = []

        let sphere1 = RaycasterTestsPrivateSupport.getSphere()
        sphere1.position.set(0, 0, -10)
        sphere1.name = "1"
        objects.append(sphere1)

        let sphere11 = RaycasterTestsPrivateSupport.getSphere()
        sphere11.position.set(0, 0, 1)
        sphere11.name = "11"
        sphere1.add(sphere11)

        let sphere12 = RaycasterTestsPrivateSupport.getSphere()
        sphere12.position.set(0, 0, -1)
        sphere12.name = "12"
        sphere1.add(sphere12)

        let sphere2 = RaycasterTestsPrivateSupport.getSphere()
        sphere2.position.set(-5, 0, -5)
        sphere2.name = "2"
        objects.append(sphere2)

        for object in objects {
            object.updateMatrixWorld()
        }

        return objects
    }
}
