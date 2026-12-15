import Testing

@testable import ThreeShaderTranspiler

#if canImport(Metal)
    import Metal
#endif

@Suite("Shader compute and subroutine support")
struct ShaderComputeAndSubroutineTests {
    @Test("compute shaders translate buffer blocks, shared arrays, and compute builtins")
    func computeShader() throws {
        let source = """
            #version 310 es
            layout(local_size_x = 8, local_size_y = 2, local_size_z = 1) in;
            layout(std430, binding = 0) buffer Data {
                vec4 values[];
            } data;
            shared float temp[8];
            void main() {
                uint i = gl_GlobalInvocationID.x;
                uint local = gl_LocalInvocationIndex;
                temp[local] = data.values[i].x;
                data.values[i] = vec4(temp[local]);
            }
            """
        let result = try ShaderTranspiler().transpileCompute(source)
        #expect(result.functionName == "compute_main")
        #expect(result.workgroupSize == ShaderWorkgroupSize(x: 8, y: 2, z: 1))
        #expect(result.storageBuffers == [ShaderStorageBuffer(name: "data", binding: 0)])
        #expect(result.msl.contains("kernel void compute_main("))
        #expect(result.msl.contains("device Data& data [[buffer(0)]]"))
        #expect(result.msl.contains("uint3 gl_GlobalInvocationID [[thread_position_in_grid]]"))
        #expect(result.msl.contains("threadgroup float temp[8];"))
        #expect(result.msl.contains("struct Data {"))
        #expect(result.msl.contains("float4 values[1];"))
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "compute_main") != nil)
        #endif
    }

    @Test("shared variables pass to compute helper functions")
    func sharedHelperFunction() throws {
        let source = """
            layout(local_size_x = 1) in;
            shared uint counter;
            uint bump() {
                counter += uint(1);
                return counter;
            }
            void main() {
                uint value = bump();
            }
            """
        let result = try ShaderTranspiler().transpileCompute(source)
        #expect(result.msl.contains("threadgroup uint counter;"))
        #expect(result.msl.contains("threadgroup uint& counter"))
        #expect(result.msl.contains("bump(counter,"))
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "compute_main") != nil)
        #endif
    }

    @Test("fragment shaders support subroutine types, implementations, and uniforms")
    func fragmentSubroutines() throws {
        let source = """
            subroutine vec4 ColorFunc(vec2 uv);
            subroutine(ColorFunc) vec4 redColor(vec2 uv) {
                return vec4(uv, 0.0, 1.0);
            }
            subroutine(ColorFunc) vec4 greenColor(vec2 uv) {
                return vec4(0.0, uv, 1.0);
            }
            subroutine uniform ColorFunc pickColor;
            void main() {
                gl_FragColor = pickColor(vec2(0.5));
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.uniforms.contains(ShaderUniform(name: "pickColor", type: .int)))
        #expect(result.msl.contains("float4 three_subroutine_ColorFunc(int selector"))
        #expect(result.msl.contains("three_subroutine_ColorFunc(threeUniforms.pickColor"))
        #expect(result.msl.contains("case 0:"))
        #expect(result.msl.contains("case 1:"))
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("fragment and vertex built-ins translate and compile")
    func builtinVariables() throws {
        let fragment = """
            varying vec2 vUv;
            void main() {
                gl_FragColor = vec4(gl_FragCoord.xyz, gl_FrontFacing ? 1.0 : 0.0) + vec4(gl_PointCoord + vUv, 0.0, 0.0);
            }
            """
        let fragmentResult = try ShaderTranspiler().transpileFragment(fragment)
        #expect(fragmentResult.msl.contains("float4 gl_FragCoord [[position]]"))
        #expect(fragmentResult.msl.contains("bool gl_FrontFacing [[front_facing]]"))
        #expect(fragmentResult.msl.contains("float2 gl_PointCoord [[point_coord]]"))
        let vertex = """
            attribute vec3 position;
            varying vec2 vUv;
            void main() {
                vUv = position.xy;
                gl_Position = vec4(float(gl_VertexID), float(gl_InstanceID), 0.0, 1.0);
            }
            """
        let vertexResult = try ShaderTranspiler().transpileVertex(vertex)
        #expect(vertexResult.msl.contains("uint threeVertexID [[vertex_id]]"))
        #expect(vertexResult.msl.contains("uint threeInstanceID [[instance_id]]"))
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let fragmentLibrary = try device.makeLibrary(source: fragmentResult.msl, options: nil)
            let vertexLibrary = try device.makeLibrary(source: vertexResult.msl, options: nil)
            #expect(fragmentLibrary.makeFunction(name: "fragment_main") != nil)
            #expect(vertexLibrary.makeFunction(name: "vertex_main") != nil)
        #endif
    }

    @Test("anonymous buffer block fields map to storage buffer access")
    func anonymousBufferBlock() throws {
        let source = """
            layout(local_size_x = 4) in;
            layout(std430, binding = 0) buffer Data {
                vec4 values[];
            };
            void main() {
                uint index = gl_GlobalInvocationID.x;
                values[index] = vec4(1.0);
            }
            """
        let result = try ShaderTranspiler().transpileCompute(source)
        #expect(result.storageBuffers.count == 1)
        #expect(result.msl.contains("device Data& three_buffer_0 [[buffer(0)]]"))
        #expect(result.msl.contains("three_buffer_0.values[index] = float4(1.0);"))
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "compute_main") != nil)
        #endif
    }

    @Test("subroutine calls in helper functions compile")
    func subroutineInHelper() throws {
        let source = """
            subroutine vec4 ColorFunc(vec2 uv);
            subroutine(ColorFunc) vec4 redColor(vec2 uv) {
                return vec4(uv, 0.0, 1.0);
            }
            subroutine uniform ColorFunc pickColor;
            vec4 evaluate(vec2 uv) {
                return pickColor(uv);
            }
            void main() {
                gl_FragColor = evaluate(vec2(0.5));
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
    }

    @Test("shared arrays pass to compute helper functions")
    func sharedArrayHelper() throws {
        let source = """
            layout(local_size_x = 4) in;
            shared uint values[4];
            uint load() {
                return values[gl_LocalInvocationIndex];
            }
            void main() {
                values[gl_LocalInvocationIndex] = uint(1);
                uint value = load();
            }
            """
        let result = try ShaderTranspiler().transpileCompute(source)
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "compute_main") != nil)
        #endif
    }

    @Test("subroutine out parameters require lvalues and compile")
    func subroutineOutParameter() throws {
        let source = """
            subroutine void Update(out vec4 value);
            subroutine(Update) void setRed(out vec4 value) {
                value = vec4(1.0, 0.0, 0.0, 1.0);
            }
            subroutine uniform Update update;
            void main() {
                vec4 color;
                update(color);
                gl_FragColor = color;
            }
            """
        let result = try ShaderTranspiler().transpileFragment(source)
        #expect(result.msl.contains("thread float4& arg0"))
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "fragment_main") != nil)
        #endif
        let invalid = """
            subroutine void Update(out vec4 value);
            subroutine(Update) void setRed(out vec4 value) {
                value = vec4(1.0);
            }
            subroutine uniform Update update;
            void main() {
                update(vec4(0.0));
                gl_FragColor = vec4(1.0);
            }
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileFragment(invalid)
        }
    }

    @Test("invalid compute and subroutine declarations are rejected")
    func rejectsInvalidDeclarations() {
        let writeOnlyRead = """
            layout(local_size_x = 1) in;
            layout(std430, binding = 0) writeonly buffer Out {
                uint data[];
            } outputData;
            void main() {
                uint value = outputData.data[0];
            }
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileCompute(writeOnlyRead)
        }
        let zeroWorkgroup = """
            layout(local_size_x = 0) in;
            void main() {}
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileCompute(zeroWorkgroup)
        }
        let std140 = """
            layout(std140, binding = 0) buffer Data {
                vec4 values[];
            };
            void main() {}
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileCompute(std140)
        }
        let prototype = """
            subroutine vec4 ColorFunc(vec2 uv);
            subroutine(ColorFunc) vec4 redColor(vec2 uv);
            subroutine uniform ColorFunc pickColor;
            void main() {
                gl_FragColor = pickColor(vec2(0.5));
            }
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileFragment(prototype)
        }
    }

    @Test("writeonly read-modify-write and inout arguments are rejected")
    func rejectsWriteOnlyReads() {
        let compound = """
            layout(local_size_x = 1) in;
            layout(std430, binding = 0) writeonly buffer Out {
                uint value;
            } outputData;
            void main() {
                outputData.value += 1u;
            }
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileCompute(compound)
        }
        let increment = """
            layout(local_size_x = 1) in;
            layout(std430, binding = 0) writeonly buffer Out {
                uint value;
            } outputData;
            void main() {
                outputData.value++;
            }
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileCompute(increment)
        }
        let inoutArgument = """
            layout(local_size_x = 1) in;
            layout(std430, binding = 0) writeonly buffer Out {
                uint value;
            } outputData;
            void bump(inout uint value) {
                value += 1u;
            }
            void main() {
                bump(outputData.value);
            }
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileCompute(inoutArgument)
        }
    }

    @Test("graphics buffer blocks, negative bindings, and overflow are rejected")
    func rejectsInvalidBuffers() {
        let fragmentBuffer = """
            layout(std430, binding = 0) buffer Data {
                vec4 value;
            } data;
            void main() {
                gl_FragColor = data.value;
            }
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileFragment(fragmentBuffer)
        }
        let negativeBinding = """
            layout(std430, binding = -1) buffer Data {
                float value;
            };
            void main() {}
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileCompute(negativeBinding)
        }
        let overflow = """
            layout(local_size_x = 9223372036854775807 + 1) in;
            void main() {}
            """
        #expect(throws: ShaderTranspilerError.self) {
            _ = try ShaderTranspiler().transpileCompute(overflow)
        }
    }

    @Test("hidden compute parameters avoid helper parameter names")
    func hiddenParameterNameCollisions() throws {
        let source = """
            layout(local_size_x = 1) in;
            layout(std430, binding = 0) buffer Data {
                float value;
            } data;
            shared uint counter;
            float helper(float data, uint counter) {
                return data + float(counter);
            }
            void main() {
                counter = uint(1);
                data.value = helper(2.0, counter);
            }
            """
        let result = try ShaderTranspiler().transpileCompute(source)
        #if canImport(Metal)
            let device = try #require(MTLCreateSystemDefaultDevice())
            let library = try device.makeLibrary(source: result.msl, options: nil)
            #expect(library.makeFunction(name: "compute_main") != nil)
        #endif
    }
}
