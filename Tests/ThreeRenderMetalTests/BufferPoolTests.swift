#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("Buffer pool")
    struct BufferPoolTests {
        @Test("Waits for the GPU frame before reusing a released buffer")
        func reusesOnlyAfterCompletion() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let tracker = FrameCompletionTracker()
            let pool = BufferPool(device: device, tracker: tracker)
            pool.beginFrame()
            let first = try pool.acquire(length: 64)
            let frame = pool.frameID
            pool.release(first, lastUsedFrame: frame)

            let second = try pool.acquire(length: 64)
            #expect(second !== first)

            tracker.markCompleted(frame)
            let third = try pool.acquire(length: 64)
            #expect(third === first)
        }

        @Test("Rounds buffer capacity up to the pool alignment")
        func roundsCapacity() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let pool = BufferPool(device: device, tracker: FrameCompletionTracker())
            pool.beginFrame()
            let handle = try pool.acquire(length: 100)
            #expect(handle.length == 256)
            #expect(handle.buffer.length >= 100)
            #expect(handle.buffer.heap != nil)
        }

        @Test("Drops free buffers that exceed the retention budget")
        func trimsFreeBuffers() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let pool = BufferPool(
                device: device,
                tracker: FrameCompletionTracker(),
                maximumFreeBytes: 256,
            )
            pool.beginFrame()
            let first = try pool.acquire(length: 256)
            let second = try pool.acquire(length: 256)
            pool.release(first)
            pool.release(second)
            #expect(pool.pooledByteCount <= 256)
            #expect(pool.pooledByteCount > 0)
            pool.trim(aggressive: true)
            #expect(pool.pooledByteCount == 0)
        }
    }
#endif
