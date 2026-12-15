import Foundation
import Testing
import ThreeHelpers

@MainActor
@Suite("InspectorUtilities")
struct InspectorUtilitiesTests {
    @Test("Stores and removes inspector items and formats labels")
    func utilities() {
        let id = "inspector-utilities-test"
        (id).setItem(["tab": "viewer", "count": 3])
        #expect((id).getItem()["tab"] as? String == "viewer")
        (id).setItem(nil)
        #expect((id).getItem().isEmpty)
        #expect((0).formatBytes() == "0 Bytes")
        #expect((1024).formatBytes() == "1.0 KB")
        #expect(("cameraPosition").splitCamelCase() == "camera Position")
        #expect(("Mesh2Basic").splitCamelCase() == "Mesh2 Basic")
        let span = InspectorValueSpan()
        (span).setText("value")
        #expect((span).getText() == "value")
        let split = (" /materials /brass.mtlx ").splitPath()
        #expect(split.path == "/materials")
        #expect(split.name == "brass.mtlx")
        let nested = ("/materials/brass.mtlx").splitPath()
        #expect(nested.path == "/materials")
        #expect(nested.name == "brass.mtlx")
    }
}
