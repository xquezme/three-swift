---
title: ThreeAudio
sidebar_label: ThreeAudio
description: AVFoundation-backed audio following the Three.js audio classes.
sidebar_position: 11
---
AVFoundation-backed audio for ThreeSwift. The API follows the Three.js audio classes.
This module depends on `ThreeObjects`, `ThreeCore`, and `ThreeMath`. It uses `AVAudioEngine` in place of the browser Web Audio graph.

## Playback

```js
const listener = new THREE.AudioListener();
const sound = new THREE.Audio( listener );
sound.setBuffer( buffer );
sound.setLoop( true );
sound.play();
```

```swift
let listener = AudioListener()
let sound = Audio(listener)
sound.setBuffer(buffer)
sound.setLoop(true)
sound.play()
```

## Positional audio

```js
const positional = new THREE.PositionalAudio( listener );
positional.setBuffer( buffer );
positional.setRefDistance( 20 );
positional.play();
```

```swift
let positional = PositionalAudio(listener)
positional.setBuffer(buffer)
positional.setRefDistance(20)
positional.play()
```

## Analysis

```js
const analyser = new THREE.AudioAnalyser( sound, 1024 );
const data = analyser.getFrequencyData();
const average = analyser.getAverageFrequency();
```

```swift
let analyser = AudioAnalyser(sound, 1024)
let data = analyser.getFrequencyData()
let average = analyser.getAverageFrequency()
```
