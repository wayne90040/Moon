@attached(member, names: arbitrary)
public macro MoAction() = #externalMacro(module: "MoonMacros", type: "MoActionMacro")

@attached(member, names: arbitrary)
public macro MoViewModel() = #externalMacro(module: "MoonMacros", type: "MoViewModelMacro")
