import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

public struct ThreeCaseNamesMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        guard let enumDecl = declaration.as(EnumDeclSyntax.self) else { return [] }
        let names: [String] = enumDecl.memberBlock.members.compactMap { member in
            guard let caseDecl = member.decl.as(EnumCaseDeclSyntax.self) else { return nil }
            return caseDecl.elements.first?.name.text
        }
        guard !names.isEmpty else { return [] }
        let isPublic = enumDecl.modifiers.contains { $0.name.text == "public" || $0.name.text == "open" }
        let access = isPublic ? "public " : ""
        let values = names.map { "\"\($0)\"" }.joined(separator: ", ")
        return [
            DeclSyntax(
                stringLiteral: "\(access)static var caseNames: [String] { [\(values)] }"
            )
        ]
    }
}
