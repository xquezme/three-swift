---
title: "ThreeCaseNamesMacro"
sidebar_label: "ThreeCaseNamesMacro"
description: "Public struct ThreeCaseNamesMacro in ThreeMacrosPlugin."
---

```swift title="Declaration"
public struct ThreeCaseNamesMacro: MemberMacro
```

## Methods

### expansion

```swift title="Declaration"
public static func expansion(
    of node: AttributeSyntax,
    providingMembersOf declaration: some DeclGroupSyntax,
    conformingTo protocols: [TypeSyntax],
    in context: some MacroExpansionContext,
) throws -> [DeclSyntax]
```

Defined in `Packages/ThreeFoundation/Sources/ThreeMacrosPlugin/ThreeCaseNamesMacro.swift` and module `ThreeMacrosPlugin`.

