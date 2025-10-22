import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftDiagnostics

public struct MoViewModelMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext) throws -> [DeclSyntax] {
            
            guard let classDecl = declaration.as(ClassDeclSyntax.self) else {
                context.diagnose(Diagnostic(
                    node: declaration, message: MacroExpansionErrorMessage("You must attach this macro to a class!")
                ))
                return []
            }
            
            let actionEnum = classDecl.memberBlock.members
                .compactMap {
                    $0.decl.as(EnumDeclSyntax.self)
                }
                .first {
                    $0.attributes.contains {
                        $0.as(AttributeSyntax.self)?.attributeName.trimmedDescription == "MoAction"
                    }
                }
            
            guard let actionEnum else {
                context.diagnose(Diagnostic(
                    node: declaration, message: MacroExpansionErrorMessage("You must @MoAction enum in class")
                ))
                return []
            }
            
            return [
                DeclSyntax(stringLiteral:"""
                let action = PassthroughSubject<\(actionEnum.name.text), Never>()
                """),
                DeclSyntax(stringLiteral:"""
                var cancellables = Set<AnyCancellable>()
                """),
            ]
        }
}
