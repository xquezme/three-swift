import Foundation
import Synchronization
import ThreeMacros

/// Errors raised while assembling shader source from chunks.
enum ShaderAssemblerError: Error, Equatable, Sendable, CustomStringConvertible {
    /// An `#include <three:chunk>` line referenced a chunk that is not registered.
    case missingChunk(name: String, line: Int)
    /// A chunk includes itself directly or indirectly.
    case recursiveInclude(name: String, line: Int)

    var description: String {
        switch self {
        case .missingChunk(let name, let line):
            return "line \(line): shader chunk '\(name)' was not found"
        case .recursiveInclude(let name, let line):
            return "line \(line): recursive shader chunk include '\(name)'"
        }
    }
}

/// Expands `#include <three:chunk>` directives, injects `#define` values, and prepends the MSL prelude.
@ThreeMemberwiseInit
struct ShaderAssembler: Sendable {
    private struct CacheEntry: Sendable {
        let source: String
        let defines: [String: String]
        let prelude: String
        let chunkFingerprint: UInt64
        let disabledChunks: Set<String>
        let result: String
    }

    private struct CacheState: Sendable {
        var buckets: [UInt64: [CacheEntry]] = [:]
        var count = 0
    }

    private static let cache = Mutex(CacheState())
    private static let maximumCachedSources = 256

    private static func pairHash(_ first: String, _ second: String) -> UInt64 {
        var hasher = Hasher()
        hasher.combine(first)
        hasher.combine(second)
        return UInt64(bitPattern: Int64(hasher.finalize()))
    }

    @ThreeInit(default: MSLPrelude.chunks)
    var chunks: [String: String]
    @ThreeInit(default: MSLPrelude.source)
    var prelude: String

    /// Returns a complete MSL source string.
    ///
    /// The output starts with the prelude, followed by `#define` lines sorted by key, then the
    /// source with every `#include <three:chunk>` line replaced by the matching chunk text.
    func assemble(
        source: String,
        defines: [String: String] = [:],
        disabledChunks: Set<String> = [],
    ) throws -> String {
        var chunkHasher = Hasher()
        chunkHasher.combine(chunks.count)
        for (name, chunk) in chunks {
            chunkHasher.combine(name)
            chunkHasher.combine(chunk.utf8.count)
        }
        let chunkFingerprint = UInt64(truncatingIfNeeded: chunkHasher.finalize())
        var bucketKey: UInt64 = Self.pairHash(source, prelude) ^ chunkFingerprint &* 0x9e37_79b9_7f4a_7c15
        bucketKey ^= UInt64(defines.count) &* 0xbf58_476d_1ce4_e5b9
        for (key, value) in defines {
            bucketKey ^= Self.pairHash(key, value)
        }
        for name in disabledChunks {
            bucketKey ^= Self.pairHash(name, "\u{0}disabled")
        }
        if let cached = Self.cache.withLock({ state -> String? in
            guard let entries = state.buckets[bucketKey] else { return nil }
            for entry in entries
            where entry.source == source && entry.prelude == prelude
                && entry.chunkFingerprint == chunkFingerprint
                && entry.defines == defines
                && entry.disabledChunks == disabledChunks
            {
                return entry.result
            }
            return nil
        }) {
            return cached
        }

        var defineLines: [String] = []
        defineLines.reserveCapacity(defines.count)
        for key in defines.keys.sorted() {
            let value = defines[key] ?? ""
            defineLines.append(value.isEmpty ? "#define \(key)" : "#define \(key) \(value)")
        }
        let resolved = try resolve(source, chunkStack: [], disabledChunks: disabledChunks)
        var lines: [String] = []
        lines.reserveCapacity(defineLines.count + 2)
        if !prelude.isEmpty {
            lines.append(prelude)
        }
        lines.append(contentsOf: defineLines)
        lines.append(resolved)
        let result = lines.joined(separator: "\n")
        let entry = CacheEntry(
            source: source,
            defines: defines,
            prelude: prelude,
            chunkFingerprint: chunkFingerprint,
            disabledChunks: disabledChunks,
            result: result,
        )
        Self.cache.withLock { state in
            if state.count >= Self.maximumCachedSources {
                state.buckets.removeAll(keepingCapacity: true)
                state.count = 0
            }
            if state.buckets[bucketKey] == nil {
                state.buckets[bucketKey] = [entry]
            } else {
                state.buckets[bucketKey, default: []].append(entry)
            }
            state.count += 1
        }
        return result
    }

    private func resolve(
        _ source: String,
        chunkStack: [String],
        disabledChunks: Set<String>,
    ) throws -> String {
        let lines = source.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var output: [String] = []
        output.reserveCapacity(lines.count)
        for (index, line) in lines.enumerated() {
            guard let name = Self.includeName(in: line) else {
                output.append(line)
                continue
            }
            guard let chunk = chunks[name] else {
                throw ShaderAssemblerError.missingChunk(name: name, line: index + 1)
            }
            if disabledChunks.contains(name) {
                output.append("")
                continue
            }
            guard !chunkStack.contains(name) else {
                throw ShaderAssemblerError.recursiveInclude(name: name, line: index + 1)
            }
            output.append(try resolve(chunk, chunkStack: chunkStack + [name], disabledChunks: disabledChunks))
        }
        return output.joined(separator: "\n")
    }

    private static func includeName(in line: String) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("#include") else { return nil }
        let remainder = trimmed.dropFirst("#include".count).trimmingCharacters(in: .whitespaces)
        guard remainder.hasPrefix("<three:"),
            let close = remainder.firstIndex(of: ">")
        else {
            return nil
        }
        let start = remainder.index(remainder.startIndex, offsetBy: "<three:".count)
        let name = String(remainder[start..<close])
        return name.isEmpty ? nil : name
    }
}
