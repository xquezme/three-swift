#if os(macOS)
    import SwiftSyntaxMacros
    import SwiftSyntaxMacrosTestSupport
    import XCTest
    @testable import ThreeMacrosPlugin

    final class ThreeCaseNamesMacroTests: XCTestCase {
        private let macros: [String: Macro.Type] = [
            "ThreeCaseNames": ThreeCaseNamesMacro.self
        ]

        func testExpandsCaseNames() {
            assertMacroExpansion(
                """
                @ThreeCaseNames
                public enum Mode {
                    case translate
                    case rotate
                    case scale
                }
                """,
                expandedSource: """
                    public enum Mode {
                        case translate
                        case rotate
                        case scale

                        public static var caseNames: [String] {
                            ["translate", "rotate", "scale"]
                        }
                    }
                    """,
                macros: macros,
            )
        }
    }
#endif
