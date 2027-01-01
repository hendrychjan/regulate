# regulate

A helper for time-based watch regulation.

For a measurement over time, optionally enable **Automatically capture precise
time**. Tap each watch-time field at the moment you observe the watch; the
corresponding precise time is captured using the configured time source. Finish
entering the observed watch time in the picker.

### Position-based regulation

Mechanical watches (both automatic and manual hand winding) don't have perfect accuracy, meaning they lose or gain usually a few seconds every day. That means that after some time, you have to manually set the time. There are some risks that come with each time you do that, like general wear and tare of the setting mechanism, for example screwing and unscrewing a screw down crown can damage the threads after some time. Because the accuracy varies based on the position of the watch, you can use that to somewhat regulate the watch just by leaving it overnight in a position that compensates the current offset. For example - your watch is currently running 8 seconds late. If you know that in a face-down position it gains a second every hour, you put it in that position overnight and in the morning your watch is regulated.

## Development

### Commands
To run drift migration (generate database backend):

```
dart run build_runner build
```

### Android setup

Install the Android SDK command-line tools and the SDK/NDK components required by Flutter, then accept the Android SDK licenses:

```bash
flutter doctor --android-licenses
flutter doctor -v
```

Resolve any Android toolchain issues reported by `flutter doctor -v` before building. The release workflow's self-hosted `regulate-flutter` runner also needs this Android toolchain configured, with licenses accepted.

For local release signing, create `android/key.properties` (this file is ignored by Git) with the following values:

```properties
storePassword=your-password
keyPassword=your-password
keyAlias=release
storeFile=/absolute/path/to/keystore.jks
```

`storePassword` must be the password that opens the keystore. If the key uses the same password, `keyPassword` can be omitted; if it differs, set `keyPassword` separately. Set `keyAlias` and `storeFile` to the values above. For this checkout, the keystore path is `/home/honza/hendrychjan-xyz.jks`. Restrict access to the keystore file (for example, `chmod 600 /path/to/keystore.jks`) and keep both it and `key.properties` private and backed up; never commit them.

The GitHub Actions Android release job requires repository Actions secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEYSTORE_PASSWORD`. Set `ANDROID_KEY_ALIAS` to `release`. If the key password differs from the keystore password, also set `ANDROID_KEY_PASSWORD`; otherwise it defaults to the keystore password. Create the base64 value from your keystore with `base64 -w 0 /path/to/keystore.jks` and save it directly as the `ANDROID_KEYSTORE_BASE64` secret; base64 is encoding, not encryption.

Once local signing is configured, build a release APK with:

```bash
./tool/build_android.sh
```

Release builds fail explicitly if signing credentials are missing. Debug builds do not require the release keystore.

### Release builds

Run the same per-platform scripts locally and in CI. Each script resolves the version from `pubspec.yaml`, fetches dependencies, builds, and writes its packaged output under `build/artifacts/`.

CI fetches dependencies once per job and sets `SKIP_PUB_GET=true` for the build scripts. You can also set this locally after running `flutter pub get`; all build commands use `--no-pub` to avoid resolving dependencies again.

```bash
./tool/build_android.sh
./tool/build_linux_appimage.sh
./tool/build_web.sh
```

To preflight all three release builds before committing, run:

```bash
./tool/test_builds.sh
```

It runs the same per-platform scripts sequentially and stops on the first failure. The Linux build downloads AppImageKit, so it requires network access.

By default, the scripts use the version and build number from `pubspec.yaml`. To test a different version locally, set both environment variables:

```bash
BUILD_NAME=0.0.1-dev.42 BUILD_NUMBER=42 ./tool/build_android.sh
BUILD_NAME=0.0.1-dev.42 BUILD_NUMBER=42 ./tool/build_linux_appimage.sh
BUILD_NAME=0.0.1-dev.42 BUILD_NUMBER=42 ./tool/build_web.sh
```

### Build outputs

- Android APK: `build/artifacts/regulate-<version>-android.apk`
- Linux AppImage: `build/artifacts/regulate-<version>-x86_64.AppImage`
- Web archive: `build/artifacts/regulate-web-<version>.zip`

The Linux script packages the Flutter bundle with `packaging/linux/regulate.desktop` and `linux/runner/resources/regulate.png`. CI analyzes and tests pushes to every branch. On `dev` and `main`, it also runs the build scripts sequentially in one job and uploads the files directly to a GitHub Release, avoiding intermediate Actions artifact storage. Pushes to `dev` create prereleases; pushes to `main` create stable releases.
