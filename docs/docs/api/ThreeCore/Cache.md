---
title: "Cache"
sidebar_label: "Cache"
description: "A global caching system used by loaders."
---

```swift title="Declaration"
public enum Cache: Sendable
```

A global caching system used by loaders.

```js
THREE.Cache.enabled = true;
THREE.Cache.add( 'key', file );
const file = THREE.Cache.get( 'key' );
```

```swift
Cache.enabled = true
Cache.add("key", data)
let cached: Data? = Cache.get("key", as: Data.self)
```

## Properties

### enabled

```swift title="Declaration"
public static var enabled: Bool
```

Whether caching is enabled.

### count

```swift title="Declaration"
public static var count: Int
```

The number of cached entries.

### keys

```swift title="Declaration"
public static var keys: [String]
```

The cached keys.

### files

```swift title="Declaration"
public static var files: [String: Any]
```

The dictionary holding cached files.

## Methods

### add

```swift title="Declaration"
public static func add<Value>(_ key: String, _ file: Value)
```

Adds a cache entry. Ignored when caching is disabled.

### get

```swift title="Declaration"
public static func get<Value>(_ key: String, as type: Value.Type = Value.self) -> Value?
```

Returns the cached value for the given key, or `nil`.

### remove

```swift title="Declaration"
public static func remove(_ key: String)
```

Removes the cached value associated with the given key.

### clear

```swift title="Declaration"
public static func clear()
```

Removes all cached values.

Defined in `Packages/ThreeFoundation/Sources/ThreeCore/Utilities/Cache.swift` and module `ThreeCore`.

