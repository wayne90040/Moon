import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftDiagnostics

public struct MoActionMacro: MemberMacro {
    
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext) throws -> [DeclSyntax] {
            
            /// only for `enum`
            guard let enumDecl = declaration.as(EnumDeclSyntax.self) else {
                context.diagnose(Diagnostic(
                    node: declaration, message: MacroExpansionErrorMessage("You must attach this macro to a enum!")
                ))
                return []
            }
            
            var newMembers = [DeclSyntax]()
            
            for member in enumDecl.memberBlock.members {
                
                /// 只取得 `enum` 的 `case`
                guard let caseDecl = member.decl.as(EnumCaseDeclSyntax.self) else {
                    continue
                }
                
                for caseParam in caseDecl.elements {
                    let caseName = caseParam.name.text
                    
                    // 有關聯值
                    if let associated = caseParam.parameterClause {
                        // 把關聯值都拿出來
                        let params = associated.parameters
                        
                        // 只有一個關聯值
                        if params.count == 1 {
                            guard let first = params.first else {
                                continue
                            }
                            let firstName = first.firstName ?? "p1"
                            let firstType = first.type.trimmedDescription
                            
                            let code =
                        """
                        var \(caseName): \(firstType)? {
                            if case .\(caseName)(let \(firstName)) = self { return \(firstName) }
                            return nil
                        }
                        """
                            
                            newMembers.append(DeclSyntax(stringLiteral: code))
                        }
                        // 很多個關聯值
                        else {
                            let enumeratedParams = params.enumerated()
                            
                            // (p1: String, p2: String, ...)
                            let tuples = enumeratedParams
                                .map {
                                    let name = $0.element.firstName?.text ?? "p\($0.offset)"
                                    let type = $0.element.type.trimmedDescription
                                    return "\(name): \(type)"
                                }
                                .joined(separator: ", ")
                            
                            // (let p1, let p2, let p3, ...)
                            let tupleLets = enumeratedParams
                                .map {
                                    let name = $0.element.firstName?.text ?? "p\($0.offset)"
                                    return "let \(name)"
                                }
                                .joined(separator: ", ")
                            
                            let tupleReturns = enumeratedParams
                                .map {
                                    let name = $0.element.firstName?.text ?? "p\($0.offset)"
                                    return name
                                }
                                .joined(separator: ", ")
                            
                            let code =
                        """
                        var \(caseName): (\(tuples))? {
                            if case .\(caseName)(\(tupleLets)) = self { return (\(tupleReturns)) }
                            return nil
                        }
                        """
                            newMembers.append(DeclSyntax(stringLiteral: code))
                        }
                    }
                    // 無關聯值
                    else {
                        let code =
                    """
                    var \(caseName): Void? {
                        if case .\(caseName) = self { return () }
                        return nil
                    }
                    """
                        newMembers.append(DeclSyntax(stringLiteral: code))
                    }
                }
            }
            
            
            return newMembers
        }
}

