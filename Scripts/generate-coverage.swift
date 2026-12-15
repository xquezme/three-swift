// Regenerates Docs/coverage manifests from the curated rows and a three.js r187 checkout.
// Usage: swift Scripts/generate-coverage.swift --upstream <path-to-three.js-checkout>

import Foundation

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let fm = FileManager.default

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

var upstreamArgument: String?
var outputArgument: String?
var arguments = Array(CommandLine.arguments.dropFirst())
var index = 0
while index < arguments.count {
    let argument = arguments[index]
    if argument == "--upstream", index + 1 < arguments.count {
        upstreamArgument = arguments[index + 1]
        index += 2
    } else if argument.hasPrefix("--upstream=") {
        upstreamArgument = String(argument.dropFirst("--upstream=".count))
        index += 1
    } else if argument == "--output", index + 1 < arguments.count {
        outputArgument = arguments[index + 1]
        index += 2
    } else if argument.hasPrefix("--output=") {
        outputArgument = String(argument.dropFirst("--output=".count))
        index += 1
    } else {
        fail("Usage: swift Scripts/generate-coverage.swift --upstream <path-to-three.js-checkout> [--output <directory>]")
    }
}

guard let upstreamArgument else {
    fail("Usage: swift Scripts/generate-coverage.swift --upstream <path-to-three.js-checkout> [--output <directory>]")
}

let upstream = URL(fileURLWithPath: upstreamArgument)
let output = URL(fileURLWithPath: outputArgument ?? root.appendingPathComponent("Docs/coverage").path)
let docsPagesDirectory = upstream.appendingPathComponent("docs/pages")
let unitTestsDirectory = upstream.appendingPathComponent("test/unit")

guard fm.fileExists(atPath: docsPagesDirectory.path) else {
    fail("Missing docs/pages under the upstream three.js checkout.")
}
guard fm.fileExists(atPath: unitTestsDirectory.path) else {
    fail("Missing test/unit under the upstream three.js checkout.")
}

try fm.createDirectory(at: output, withIntermediateDirectories: true)

func files(under directory: URL, matching predicate: (URL) -> Bool) -> [URL] {
    guard let enumerator = fm.enumerator(at: directory, includingPropertiesForKeys: nil) else { return [] }
    var result: [URL] = []
    for case let url as URL in enumerator {
        var isDirectory: ObjCBool = false
        guard fm.fileExists(atPath: url.path, isDirectory: &isDirectory), !isDirectory.boolValue else { continue }
        if predicate(url) { result.append(url) }
    }
    return result.sorted { $0.path < $1.path }
}

func read(_ url: URL) -> String {
    (try? String(contentsOf: url, encoding: .utf8)) ?? ""
}

func splitRow(_ line: String) -> [String]? {
    guard line.hasPrefix("|"), line.hasSuffix("|") else { return nil }
    let inner = String(line.dropFirst().dropLast())
    return inner.split(separator: "|", omittingEmptySubsequences: false)
        .map { $0.trimmingCharacters(in: .whitespaces) }
}

func rowLine(_ cells: [String]) -> String {
    "| " + cells.joined(separator: " | ") + " |"
}

func lastSourcePath(forPage page: String) -> String {
    let text = read(docsPagesDirectory.appendingPathComponent(page + ".html.md"))
    let pattern = #"https://github\.com/mrdoob/three\.js/blob/[^)\s]+"#
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return "" }
    let range = NSRange(text.startIndex..., in: text)
    guard let match = regex.matches(in: text, range: range).last,
          let matchRange = Range(match.range, in: text) else { return "" }
    let link = String(text[matchRange])
    guard let marker = link.range(of: "three.js/blob/master/") else { return "" }
    return String(link[marker.upperBound...])
}

func inferKind(page: String, sourcePath: String) -> String {
    if page == "global" || page == "index" { return "Manual" }
    if page == "TSL" { return "TSL reference" }
    if page.hasPrefix("module-") {
        return sourcePath.hasPrefix("examples/jsm/") ? "Addon module" : "Module"
    }
    if sourcePath.hasPrefix("examples/jsm/") { return "Addon class" }
    if sourcePath.contains("/nodes/") { return "Node/TSL" }
    if sourcePath.hasPrefix("src/renderers/common/") ||
        sourcePath.hasPrefix("src/renderers/webgpu/") ||
        sourcePath.hasPrefix("src/renderers/webgl-fallback/") {
        return "Renderer internal"
    }
    if sourcePath.hasPrefix("src/") { return "Core class" }
    return "Unknown"
}

func parseDocsRows(_ text: String) -> [String: [String]] {
    var rows: [String: [String]] = [:]
    for line in text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) {
        guard let cells = splitRow(line), cells.count == 6 else { continue }
        if cells[0] == "Upstream page" || cells[0].hasPrefix("---") { continue }
        rows[cells[0]] = cells
    }
    return rows
}

func docsMarkdown(rows: [String: [String]]) -> (String, Int, [String: Int], [String: Int]) {
    let pages = files(under: docsPagesDirectory) { $0.lastPathComponent.hasSuffix(".html.md") }
        .map { $0.lastPathComponent.replacingOccurrences(of: ".html.md", with: "") }
        .sorted()
    var statusCounts: [String: Int] = [:]
    var kindCounts: [String: Int] = [:]
    var outputRows: [String] = []

    for page in pages {
        let cells: [String]
        if let existing = rows[page] {
            cells = existing
        } else {
            let sourcePath = lastSourcePath(forPage: page)
            cells = [page, inferKind(page: page, sourcePath: sourcePath), "planned", "—", "—", "New upstream page; not mapped yet."]
        }
        outputRows.append(rowLine(cells))
        statusCounts[cells[2], default: 0] += 1
        kindCounts[cells[1], default: 0] += 1
    }

    var lines: [String] = [
        "# Three.js r187 docs page coverage",
        "",
        "Snapshot: \(pages.count) upstream documentation pages from `docs/pages/*.html.md`.",
        "",
        "## Status legend",
        "",
        "- `ported` — public API and primary behavior are present in ThreeSwift.",
        "- `partial` — the type is present but a material part of upstream API or renderer behavior is deferred.",
        "- `planned` — not ported yet; the mapped module and type name identify the intended destination where one is known.",
        "- `not applicable` — browser, DOM, WebXR, WebGPU-internal, or third-party-dependent surface that does not fit the Metal-only Swift port.",
        "",
        "## Kind legend",
        "",
        "- `Core class` — upstream `src` class or type page outside the node/TSL renderer tree.",
        "- `Addon class` — `examples/jsm` add-on class page.",
        "- `Addon module` — `examples/jsm` module page.",
        "- `Module` — core module page.",
        "- `Node/TSL` — node graph, node material, or TSL class page.",
        "- `Renderer internal` — WebGPU/common renderer internal class page.",
        "- `TSL reference` — TSL API reference page.",
        "- `Manual` — top-level docs index or global page.",
        "",
        "## Summary",
        "",
        "| Status | Pages |",
        "|---|---:|",
    ]
    for status in ["ported", "partial", "planned", "not applicable"] {
        lines.append("| `\(status)` | \(statusCounts[status, default: 0]) |")
    }
    lines.append("| **Total** | **\(pages.count)** |")
    lines += ["", "| Kind | Pages |", "|---|---:|"]
    for kind in ["Core class", "Addon class", "Addon module", "Module", "Node/TSL", "Renderer internal", "TSL reference", "Manual"] {
        lines.append("| \(kind) | \(kindCounts[kind, default: 0]) |")
    }
    lines.append("| **Total** | **\(pages.count)** |")
    lines += ["", "## Mapping", "", "| Upstream page | Kind | Status | ThreeSwift module | Primary type | Notes |", "|---|---|---|---|---|---|"]
    lines += outputRows
    return (lines.joined(separator: "\n") + "\n", pages.count, statusCounts, kindCounts)
}

func parseTestRows(_ text: String) -> [String: [String]] {
    var rows: [String: [String]] = [:]
    for line in text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) {
        guard let cells = splitRow(line), cells.count == 5 else { continue }
        if cells[0] == "Upstream test path" || cells[0].hasPrefix("---") { continue }
        let key = cells[0].trimmingCharacters(in: CharacterSet(charactersIn: "`"))
        rows[key] = cells
    }
    return rows
}

func testArea(path: String) -> String {
    let parts = path.split(separator: "/").map(String.init)
    let stem = String(parts.last!.dropLast(".tests.js".count))
    return parts.dropLast().joined(separator: "/") + " / " + stem
}

func testsMarkdown(rows: [String: [String]]) -> (String, Int, [String: Int], [String: Int]) {
    let basePath = unitTestsDirectory.standardizedFileURL.path
    let paths = files(under: unitTestsDirectory) { $0.lastPathComponent.hasSuffix(".tests.js") }
        .map { url -> String in
            let path = url.standardizedFileURL.path
            if path.hasPrefix(basePath + "/") {
                return String(path.dropFirst(basePath.count + 1))
            }
            return url.lastPathComponent
        }
        .sorted()
    var statusCounts: [String: Int] = [:]
    var areaCounts: [String: Int] = [:]
    var outputRows: [String] = []

    for path in paths {
        let cells: [String]
        if let existing = rows[path] {
            cells = existing
        } else {
            cells = ["`\(path)`", testArea(path: path), "—", "planned", "New upstream test; not mapped yet."]
        }
        outputRows.append(rowLine(cells))
        statusCounts[cells[3], default: 0] += 1
        let area = path.split(separator: "/").first.map(String.init) ?? path
        areaCounts[area, default: 0] += 1
    }

    var lines: [String] = [
        "# Three.js r187 upstream test migration coverage",
        "",
        "Snapshot: \(paths.count) upstream test files from `test/unit/**/*.tests.js`.",
        "",
        "## Status legend",
        "",
        "- `migrated` — a Swift Testing suite covers the upstream test file's class and primary behavior.",
        "- `partially migrated` — a Swift suite covers part of the class or behavior; the missing slice is listed in the notes.",
        "- `native-only equivalent` — the upstream behavior is covered by a native Swift suite under a different name, because the Metal path replaces the upstream implementation.",
        "- `planned` — no Swift test suite covers this upstream test file yet.",
        "",
        "## Swift test files",
        "",
        "Paths are relative to `Tests/`. Test support files are omitted.",
        "",
        "## Summary",
        "",
        "| Status | Test files |",
        "|---|---:|",
    ]
    for status in ["migrated", "partially migrated", "native-only equivalent", "planned"] {
        lines.append("| `\(status)` | \(statusCounts[status, default: 0]) |")
    }
    lines.append("| **Total** | **\(paths.count)** |")
    lines += ["", "| Area | Test files |", "|---|---:|"]
    for area in areaCounts.keys.sorted() {
        lines.append("| `\(area)` | \(areaCounts[area] ?? 0) |")
    }
    lines.append("| **Total** | **\(paths.count)** |")
    lines += ["", "## Mapping", "", "| Upstream test path | Area / class | Swift test file(s) | Status | Notes |", "|---|---|---|---|---|"]
    lines += outputRows
    lines += [
        "",
        "## Native-only test coverage",
        "",
        "Native-only suites have no single upstream test file in r187: `ThreeControlsTests`, `ThreeRenderMetalTests`, `ThreePostprocessingTests`, `ThreeDSLTests`, `ThreeCodecsTests`, `ThreeShaderTranspilerTests`, `ThreeSnapshotTestingTests`, `ThreeSwiftTests`, `ThreeMacrosTests`, `ThreeExportersTests` (GLTF, KTX2, OBJ, PLY, STL, with OBJExporter also matching an upstream file), and the additional `ThreeMathTests`, `ThreeCoreTests`, `ThreeGeometriesTests`, `ThreeObjectsTests`, `ThreeTexturesTests`, and `ThreeCurvesTests` files for types that upstream does not test directly. See `Docs/coverage/README.md` for the coverage approach.",
    ]
    return (lines.joined(separator: "\n") + "\n", paths.count, statusCounts, areaCounts)
}

let docsURL = output.appendingPathComponent("docs-pages.md")
let testsURL = output.appendingPathComponent("upstream-tests.md")

let docsText = docsMarkdown(rows: parseDocsRows(read(docsURL)))
try docsText.0.write(to: docsURL, atomically: true, encoding: .utf8)
print("Wrote \(docsURL.path): \(docsText.1) docs pages (\(docsText.2))")

let testsText = testsMarkdown(rows: parseTestRows(read(testsURL)))
try testsText.0.write(to: testsURL, atomically: true, encoding: .utf8)
print("Wrote \(testsURL.path): \(testsText.1) upstream test files (\(testsText.2))")
