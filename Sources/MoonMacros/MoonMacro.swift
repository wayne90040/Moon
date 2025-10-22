import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

@main
struct MoonPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        MoActionMacro.self,
        MoViewModelMacro.self
    ]
}
