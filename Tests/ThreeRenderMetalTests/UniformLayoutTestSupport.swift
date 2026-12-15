#if canImport(Metal)
    import Testing

    enum UniformLayoutTestSupportSupport {
        /// Checks the MSL size and stride of a uniform mirror that is bound by raw struct bytes.
        static func expectUniformLayout<T>(_ type: T.Type, size: Int, stride: Int) {
            #expect(MemoryLayout<T>.size == size)
            #expect(MemoryLayout<T>.stride == stride)
        }

        /// Checks field offsets against the MSL layout.
        static func expectUniformOffsets<T>(_ type: T.Type, _ fields: [(String, PartialKeyPath<T>, Int)]) {
            for (name, keyPath, expected) in fields {
                #expect(
                    MemoryLayout<T>.offset(of: keyPath) == expected,
                    "\(name): \(String(describing: MemoryLayout<T>.offset(of: keyPath)))",
                )
            }
        }
    }

#endif
