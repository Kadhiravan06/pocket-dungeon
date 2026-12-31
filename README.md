# Pocket Dungeon

Offline-first, single-player real-time roguelike built with Flutter and Flame.
See [PLAN.md](PLAN.md) for the MVP rules and scope.

## Run

The Flutter stable version is pinned in `.mise.toml`.

```sh
mise install
mise exec -- flutter pub get
JAVA_HOME="$HOME/Android/jdk-21" \
PATH="$HOME/Android/jdk-21/bin:$PATH" \
ANDROID_HOME="$HOME/Android/Sdk" ANDROID_SDK_ROOT="$HOME/Android/Sdk" \
  mise exec -- flutter run
```

Use a supported JDK (Java 21 in this setup); Java 27 currently fails Gradle's
build-script parsing. An Android emulator or device must be running and visible
to `adb`. The first build can take a while while Gradle downloads its Android
build dependencies.

## Controls

- Drag the left pad to move.
- Tap **ATTACK** to strike the nearest enemy in range.
- Tap **DODGE** to dash in the current movement/facing direction.
- Red marked circles show incoming enemy attacks; dodge out before the mark
  resolves.
- Pause from the top-right button. Choose a temporary upgrade between floors.

## Modes and progression

- **Quick:** two encounter rooms and a boss; target about 2 minutes.
- **Normal:** six encounter rooms and a boss; target about 10 minutes.
- Victories award permanent Embers (1 Quick, 5 Normal). Failures award none.
- Spend Embers on capped health/damage upgrades or cosmetic dyes. Progress is
  stored locally on the device.

## Releases

Download the latest Android APK from
[GitHub Releases](https://github.com/Kadhiravan06/pocket-dungeon/releases/latest).
This first `0.1.0` release is an early playable MVP; combat balance and full
run lengths still need more playtesting.
The APK is built in release mode but currently uses Android's debug signing
configuration. It is suitable for direct testing/sideloading, not Play Store
distribution; future APK updates must use the same signing key.

## Checks

```sh
mise exec -- dart format lib test
mise exec -- flutter analyze
mise exec -- flutter test
JAVA_HOME="$HOME/Android/jdk-21" \
PATH="$HOME/Android/jdk-21/bin:$PATH" \
ANDROID_HOME="$HOME/Android/Sdk" ANDROID_SDK_ROOT="$HOME/Android/Sdk" \
  mise exec -- flutter build apk --release
JAVA_HOME="$HOME/Android/jdk-21" \
PATH="$HOME/Android/jdk-21/bin:$PATH" \
ANDROID_HOME="$HOME/Android/Sdk" ANDROID_SDK_ROOT="$HOME/Android/Sdk" \
  mise exec -- flutter build apk --debug
```
