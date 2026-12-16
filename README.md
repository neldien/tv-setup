# A faster, quieter Google TV

This is a record of how one slow Google TV became fast and calm. The TV is a
2022 Hisense with Android TV 12 and 2.4 GB of memory. The same steps apply to
most Google TV and Android TV sets.

Each step is reversible. No step needs root.

## Result

| | Before | After |
|---|---|---|
| Free memory | 467 MB | about 600 MB |
| Swap in use | 785 MB of 921 MB | about 450 MB |
| Home screen app | Google TV, about 140 MB | Plume, 45 to 80 MB |
| Time since the last restart | 133 days | 7 days at most |

The cause of the slow TV was memory, not Wi-Fi and not the processor. Apps that
nobody used started at power-on and stayed in memory. The TV never restarted.

## What you need

- A computer on the same network as the TV.
- `adb`. On macOS: `brew install --cask android-platform-tools`.
- `ffmpeg`, only for the wallpaper step.

Set the address of your TV one time:

```sh
export TV=192.168.1.50:5555   # use the address of your TV
```

## 1. Turn on ADB

1. On the TV, open Settings, System, About. Press OK on "Android TV OS build" 7 times.
2. Open Settings, System, Developer options. Turn on "USB debugging".
3. On the computer, run `adb connect $TV`.
4. On the TV, select "Always allow" and press OK. A person must do this at the TV.

## 2. Measure first

```sh
scripts/tv.sh mem
```

Write the numbers down. Run it again after each step.

## 3. Restart the TV

```sh
adb -s $TV reboot
```

A TV in standby does not restart. This step alone gives back a lot of memory.

## 4. Make the animations shorter

```sh
scripts/tune.sh animations
```

This sets the three animation scales to 0.5. The TV feels faster at once.

## 5. Disable the apps you never use

1. Open `scripts/apps-to-disable.txt` and edit the list. Keep each app you use.
2. Run `scripts/tune.sh disable`.
3. To undo one app: `adb -s $TV shell pm enable <package>`.

`pm disable-user` hides the app and stops it. It does not delete the app.

## 6. Restart the TV each week

A weekly restart keeps the memory clean. Use the tool you have:

- **Home Assistant**: add the "Android Debug Bridge" integration, then use the
  automation in `home-assistant/tv-weekly-restart.yaml`.
- **A computer that is always on**: a weekly `adb -s $TV reboot` in cron.

## 7. Change the home screen

The stock Google TV home screen uses about 140 MB and keeps the streaming apps
busy in the background. A plain launcher uses half of that or less.

This TV uses [Plume](https://github.com/aradhyas8/Plume_Launcher), version 1.8.
It shows one apps row, a continue-watching row, a clock, and the weather.

**Check the download before you install it.** The developer uploads the app
file by hand, so the download is not proven to match the source code. For
version 1.8 a build from source matched the official file in all 115 internal
files. `docs/verify-plume.md` shows how to repeat that check for a new version.

```sh
adb -s $TV install Plume-1.8.apk
adb -s $TV shell cmd package set-home-activity dev.plume/.MainActivity
```

To go back to the home screen you had before, remove Plume:

```sh
adb -s $TV uninstall dev.plume
```

Do not give Plume the accessibility service or the `WRITE_SECURE_SETTINGS`
grant. It works without them.

> **Warning.** Some guides tell you to disable
> `com.google.android.tungsten.setupwraith` so that the Home button opens the
> new launcher. On this TV that command removed the saved Wi-Fi network one
> second later. Do it only when you stand at the TV, and be ready to join the
> Wi-Fi again in Settings.

## 8. Make the home screen calm

The default look was hard to use. Three settings fixed it:

- **A quiet background.** A sharp photo behind the tiles is noisy. Make a
  blurred, darker copy of a photo you like and send it to the TV:

  ```sh
  scripts/quiet-wallpaper.sh my-photo.jpg Quiet_Photo
  ```

  Then select it in Plume settings, Wallpaper, My Photos, My uploads.
- **Colour icons.** Plume settings, Apps row, Icon style, Colour.
- **A short apps row.** Plume settings, Apps row, Choose apps. Keep only the
  apps you open each week. The grid icon at the top shows all other apps.

Keep the beautiful, detailed pictures for the screensaver. No tiles cover them
there. Google Ambient mode shows art with the title and a clock, and it starts
after 10 minutes without a button press.

## 9. Control the TV from the computer

`scripts/tv.sh` sends remote keys and reads the text on the screen. It is
useful when you want to change settings without the remote.

```sh
scripts/tv.sh key HOME DPAD_UP DPAD_CENTER
scripts/tv.sh screen          # the text on the screen, ">" marks the focus
scripts/tv.sh shot home       # screenshot in ./shots/home.png
```

Never use it to press "Allow" on a security prompt. A person at the TV must do that.

## 10. Optional: the next prayer time on the home screen

`patches/plume-1.8-prayer.patch` adds the next prayer and its time after the
weather, for example "Maghrib 4:52 pm". The TV computes the times itself with
the ISNA method. You build Plume with the patch and your own signing key.
`docs/prayer-time.md` has the steps and the cost: Plume's own updater can then
only tell you about a new version, not install it.

## Files

| File | Purpose |
|---|---|
| `scripts/tv.sh` | Remote keys, screen text, screenshots, memory reading |
| `scripts/tune.sh` | Animation scales and the list of disabled apps |
| `scripts/apps-to-disable.txt` | The apps that this TV does not use |
| `scripts/quiet-wallpaper.sh` | Makes a blurred, darker wallpaper and sends it to the TV |
| `scripts/compare-apk.py` | Compares two app files entry by entry |
| `docs/verify-plume.md` | How to build Plume from source and compare it |
| `docs/prayer-time.md` | How to build Plume with the next prayer time |
| `patches/plume-1.8-prayer.patch` | The change to Plume 1.8 for the prayer time |
| `home-assistant/tv-weekly-restart.yaml` | The weekly restart automation |
