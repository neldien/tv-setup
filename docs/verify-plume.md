# Check that the Plume download matches its source code

Plume's developer uploads each release by hand. So the download is not proven
to come from the public source code. This check proves it for one version: you
build the app from the source and compare the result with the download.

For version 1.8, at commit `67cc772`, the build and the official file matched
in all 115 entries. Only the signer differed.

The check takes about 10 minutes the first time and needs about 1.5 GB of disk.

## 1. Install the build tools (macOS)

```sh
brew install openjdk@21
brew install --cask android-commandlinetools
export JAVA_HOME=/opt/homebrew/opt/openjdk@21
export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools
export PATH="$JAVA_HOME/bin:$PATH"
yes | sdkmanager --licenses
sdkmanager "platforms;android-36" "platform-tools"
```

## 2. Get Gradle and check its checksum

Use the Gradle version that `gradle/wrapper/gradle-wrapper.properties` names.
Do not run the `gradlew` file or the wrapper jar from the repository. They are
binary files that nobody reviewed.

```sh
mkdir -p ~/plume-build && cd ~/plume-build
V=9.4.1
curl -fsSLO https://services.gradle.org/distributions/gradle-$V-bin.zip
curl -fsSLO https://services.gradle.org/distributions/gradle-$V-bin.zip.sha256
echo "$(cat gradle-$V-bin.zip.sha256)  gradle-$V-bin.zip" | shasum -a 256 -c
unzip -q gradle-$V-bin.zip
```

## 3. Get the source and read the build files

```sh
git clone https://github.com/aradhyas8/Plume_Launcher src
git -C src checkout 67cc772   # the commit that this check used for version 1.8
rm -f src/gradlew src/gradlew.bat src/gradle/wrapper/gradle-wrapper.jar
```

Read these three files before you build. A build runs the code in them.

- `src/settings.gradle.kts`: only `google()`, `mavenCentral()`, and `gradlePluginPortal()` as sources.
- `src/build.gradle.kts`: only the Android Gradle plugin.
- `src/app/build.gradle.kts`: no dependencies other than JUnit for tests.

If a new version adds a repository, a plugin, or a dependency, stop and look at it.

## 4. Build

```sh
export GRADLE_USER_HOME=~/plume-build/gradle-home
./gradle-9.4.1/bin/gradle -p src --no-daemon :app:assembleRelease
```

The result is `src/app/build/outputs/apk/release/app-release.apk`.

## 5. Compare with the official file

```sh
curl -fsSLO https://github.com/aradhyas8/Plume_Launcher/releases/download/v1.8/Plume-1.8.apk
python3 -I /path/to/tv-setup/scripts/compare-apk.py Plume-1.8.apk src/app/build/outputs/apk/release/app-release.apk
```

"RESULT: the two files have the same content" means the official file contains
exactly the source you built.

## Which file to install

Install the **official** file if you want Plume's own updater to work. Android
accepts an update only from the same signer, and your build has your signer.

Repeat this check before you accept each update. An update is new code.

## What the source review found in 1.8

- No third-party libraries. The app is 577 KB.
- It contacts Open-Meteo for the weather, ipwho.is for the city, Bing for the
  default wallpaper, GitHub for updates and wallpapers, TMDB for artwork, and
  ESPN for sports scores.
- The updater checks GitHub one time each day. It installs only when you press Install.
- The accessibility service and the `WRITE_SECURE_SETTINGS` grant are optional.
  Leave both off.
