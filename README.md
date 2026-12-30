# scratcher_ce

[![pub package](https://img.shields.io/pub/v/scratcher_ce.svg)](https://pub.dev/packages/scratcher_ce)

A maintained fork of [scratcher](https://pub.dev/packages/scratcher) by Kamil Rykowski. The last scratcher release is from November 2023. Same API.

**Switching from scratcher:** change the dependency to `scratcher_ce: ^2.6.2` and imports to `package:scratcher_ce/scratcher.dart`. Nothing else changes.

**What's fixed in this fork**
- No more `Null check operator used on a null value` crash from `reset(duration: ...)` when the card is closed before the transition ends, or when it resizes while being removed
- If the cover `image` fails to load (bad URL, no internet) the card still shows, covered with `color`, instead of staying blank forever
- The cover image goes through Flutter's image cache, is released when the card is disposed, and changing `image` now updates the card


Scratch card widget which temporarily hides content from the user.

![Demo](https://media.giphy.com/media/fXztsRTXoKsVuChtTl/giphy.gif)

<img src="https://raw.githubusercontent.com/Munawer-Ali/scratcher_ce/master/screenshots/scratcher.png" width="360" alt="Scratch card partly scratched" />

## Features

- Supported platforms:
  - Android
  - iOS
  - Web (CanvasKit only)
- Cover content with full color or custom image 
- Track the scratch progress and threshold
- Fully configurable

## Getting started

1. First thing you need to do is adding the scratcher as a project dependency in `pubspec.yaml`:
```yaml
dependencies:
 scratcher_ce: ^2.6.2
```

2. Now you can install it by running `flutter pub get` or through code editor.

## Setting up

1. Import the library:
```dart
import 'package:scratcher_ce/scratcher.dart';
```

2. Cover desired widget with the scratch card:

```dart
Scratcher(
  brushSize: 30,
  threshold: 50,
  color: Colors.red,
  onChange: (value) => print("Scratch progress: $value%"),
  onThreshold: () => print("Threshold reached, you won!"),
  child: Container(
    height: 300,
    width: 300,
    color: Colors.blue,
  ),
)
```

## Properties

Property | Type | Description
--- | --- | ---
child | Widget | Widget rendered under the scratch area.
enabled | bool | Whether new scratches can be applied.
threshold | double | Percentage level of scratch area which should be revealed to complete.
brushSize | double | Size of the brush. The bigger it is the faster user can scratch the card.
accuracy | ScratchAccuracy | Determines how accurate the progress should be reported. Lower accuracy means higher performance.
color | Color | Color used to cover the child widget.
image | Image | Image widget used to cover the child widget.
rebuildOnResize | bool | Determines if the scratcher should rebuild itself when space constraints change (resize).
onChange | Function | Callback called when new part of area is revealed (min 0.1% difference).
onThreshold | Function | Callback called when threshold is reached (only when defined).
onScratchStart | Function | Callback called when scratching starts.
onScratchUpdate | Function | Callback called during scratching.
onScratchEnd | Function | Callback called when scratching ends.

## Programmatic access

You can control the Scratcher programmatically by assigning the `GlobalKey` to the widget.

```dart
final scratchKey = GlobalKey<ScratcherState>();

Scratcher(
  key: scratchKey,
  // remaining properties
)
```

After assigning the key, you can call any exposed methods e.g.:

```dart
RaisedButton(
  child: const Text('Reset'),
  onPressed: () {
    scratchKey.currentState.reset(duration: Duration(milliseconds: 2000));
  },
);
```

Method | Description
--- | ---
reset | Resets the scratcher state to the initial values.
reveal | Reveals the whole scratcher, so than only original child is displayed.

## Example Project

There is a crazy example project in the `example` folder. Check it out to see most of the available options.

## Resources

- [https://www.youtube.com/watch?v=EM4D1pUpadA](https://www.youtube.com/watch?v=EM4D1pUpadA) by The CS Guy

## FAQ

**Is scratcher still maintained?**
The last scratcher release was 2.5.0 in November 2023 and newer issues and pull requests haven't been merged. `scratcher_ce` keeps the same API and fixes the crashes.

**I get "Null check operator used on a null value" in ScratcherState.reset. How do I fix it?**
That happens in `scratcher` when the delayed part of `reset(duration: ...)` runs after the card was removed. Switch to `scratcher_ce`, which cancels it on dispose.

**My scratch card is blank / never shows when I use Image.network.**
In `scratcher` a failed image load never finishes, so the card waits forever. `scratcher_ce` falls back to the plain `color` cover.

**Where do I report bugs?**
On the [issue tracker](https://github.com/Munawer-Ali/scratcher_ce/issues).
