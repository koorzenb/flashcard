# FlashCard

App for practicing foreign language vocabulary.

## Getting Started

- install [fvm](https://fvm.app/documentation/getting-started/installation) and use the version in "./.vscode/settings.json"
- requires installation of [SED](https://gnuwin32.sourceforge.net/packages/sed.htm)
- run **build-prod-apk.bat** to build the apk file.

Releases

- Releases can be found in the [releases](./release/) folder

## App icon & splash

The Android launcher icon and launch screen are generated from the PNGs in `assets/icons/` by
[flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) and
[flutter_native_splash](https://pub.dev/packages/flutter_native_splash). Their settings are the
`flutter_launcher_icons:` and `flutter_native_splash:` blocks in `pubspec.yaml`.

| File | Used for |
| --- | --- |
| `launcher_icon.png` | Legacy (pre-Android 8) launcher icon: 1152×1152, card stack on a `#00a9ff` circle, transparent corners |
| `launcher_foreground.png` | Adaptive icon foreground: 1024×1024 transparent, stack centred inside the central ~600 px safe zone (the background is the colour `#00a9ff`) |
| `splash_android12.png` | Launch screen icon on every Android version: 1152×1152 transparent, stack inside the central ~640 px circle |

The blue is `#00a9ff` everywhere (also `@color/custom_blue`). Android 12+ draws the launcher
icon on a circle during the splash; the config sets that circle to the same blue, so it blends into
the background in light and dark mode.

To change the icon or splash:

1. Replace the source PNGs in `assets/icons/` (keep the sizes and transparent safe-zone margins above).
2. Regenerate the Android resources:

   ```
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
   ```

3. Uninstall the app (or force-stop it) and cold-start it on an Android 11 and an Android 12+ emulator to check.

Never hand-edit the generated files in `android/app/src/main/res` (`mipmap-*`, `drawable*/`,
`values*/styles.xml` splash items, `ic_launcher_background` in `colors.xml`): the next run overwrites them.

# Authentication

- The app uses Firebase Authentication for user sign-in and sign-out.
- Once signed in, Firebase maintains the user's authentication state, which is used to determine whether to show the sign-in screen or the home screen.
