import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct ThreeMacrosPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        ThreeFlagMacro.self,
    ]
}
