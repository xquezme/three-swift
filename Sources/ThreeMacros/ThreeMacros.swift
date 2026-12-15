@attached(member, names: arbitrary)
public macro ThreeFlag(_ name: String) = #externalMacro(module: "ThreeMacrosPlugin", type: "ThreeFlagMacro")
