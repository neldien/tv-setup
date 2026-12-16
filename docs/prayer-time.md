# Show the next prayer time on the Plume home screen

This patch adds one text to Plume 1.8, after the date and the weather, for
example "Maghrib 4:52 pm". After Isha it shows the Fajr of the next day.

Status: the patched app builds, and all 314 unit tests of Plume pass with it.
It was not yet installed on a TV when this page was written.

## What the patch does

- `Prayer.kt` computes the five times on the TV. It makes no network request.
- The place is the one that Plume already has for the weather. Turn on the
  weather in Plume settings, Clock & weather, so that the TV knows a place.
- The method is ISNA: Fajr and Isha at 15 degrees, standard Asr, and Dhuhr one
  minute after solar noon. A published ISNA timetable for San Francisco agrees
  on 122 days: Fajr, Maghrib, and Isha to the minute, Asr within one minute.
- `PrayerTest.kt` checks 13 days, with both clock changes and a leap day.
- The updater still tells you about a new version. It does not install it,
  because your build has your own signer. See "Updates" below.

To use another method, change `FAJR_ANGLE` and `ISHA_ANGLE` in `Prayer.kt`.
For the Hanafi Asr time, set `ASR_FACTOR` to 2. The test values are for the
ISNA method, so change or remove the test if you change the method.

## Build it

First do steps 1 to 3 of [verify-plume.md](verify-plume.md). Then:

```sh
cd ~/plume-build
git -C src apply /path/to/tv-setup/patches/plume-1.8-prayer.patch
```

Make a signing key one time. Keep the key file and its password. A later build
can update the app on the TV only if it has the same key.

```sh
mkdir -p keys && chmod 700 keys
keytool -genkeypair -keystore keys/plume-local.jks -alias plume \
  -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Plume local build"
```

Create the file `src/keystore.properties` with these four lines. Git ignores
this file.

```
storeFile=/full/path/to/plume-build/keys/plume-local.jks
storePassword=<the password you typed>
keyAlias=plume
keyPassword=<the password you typed>
```

Run the tests and build:

```sh
export GRADLE_USER_HOME=~/plume-build/gradle-home
./gradle-9.4.1/bin/gradle -p src --no-daemon :app:testDebugUnitTest :app:assembleRelease
```

The app file is `src/app/build/outputs/apk/release/app-release.apk`.

## Install it

Android treats your build as a different app from the official Plume, because
the signer differs. So the official Plume must go first, and its settings go
with it. Write down your settings before you start.

```sh
adb -s $TV uninstall dev.plume
adb -s $TV install src/app/build/outputs/apk/release/app-release.apk
adb -s $TV shell cmd package set-home-activity dev.plume/.MainActivity
```

Then set the wallpaper, the icon style, the apps row, and the weather again.

## Updates

Your build cannot take the official update file. When Plume shows that a new
version is out:

1. Get the new source and read what changed.
2. Apply this patch again. Fix it by hand if the code around it moved.
3. Build with the same key and install with `adb install -r`. The settings stay.

## License

Plume is GPL-3.0. This patch changes Plume's code, so the patch is GPL-3.0 too.
