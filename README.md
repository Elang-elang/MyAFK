# MyAFK

Android virtual device project for GitHub Codespaces.

## Important limitations

- This is an Android Emulator, not an iOS device. Apple App Store cannot run on Android.
- The AVD uses the Android 15 Google Play x86_64 system image.
- The emulator is configured for software CPU emulation because nested KVM is generally unavailable in Codespaces. Android documentation warns that `-accel off` is very slow and requires `ANDROID_I_WANT_MY_TCG=yes`.
- This setup is suitable for experimentation and light apps. It is **not a performance guarantee for games**, especially 3D games.
- Codespaces sessions have a maximum lifetime of 12 hours. Idle timeout is configurable up to 240 minutes. No script here attempts to bypass those limits.
- Game server disconnects, AFK rules, and progress persistence depend on the game itself.
- The `.data/` directory is persistent within the Codespace filesystem but is intentionally excluded from Git. Do not delete the Codespace if you need its local Android data.

## Recommended Codespaces machine

The devcontainer requests at least:
- 8 CPU cores
- 16 GB RAM
- 64 GB storage

If available, choose the 8-core / 32-GB RAM / 64-GB storage machine type. The exact options depend on account and repository eligibility. GitHub's current machine list is authoritative.

The AVD is configured with 6 GB guest RAM, 4 virtual CPU cores, 40 GB data partition, and 4 GB SD card. The disk partition is a virtual maximum; actual Codespace disk capacity is the limiting factor.

## Create the repository

1. Create a **Private** GitHub repository named `MyAFK`.
2. Upload/extract the contents of this ZIP into the repository root. The `.devcontainer` folder must be at the root.
3. Commit and push to the `main` branch.
4. Create a Codespace from `MyAFK`.
5. Choose a machine type meeting the requested host requirements (prefer 8 cores / 32 GB RAM / 64 GB storage, if offered).

## First start

In the Codespaces terminal:

```bash
chmod +x .devcontainer/setup.sh scripts/*.sh
export MYAFK_PASSWORD='replace-this-with-a-long-random-password'
./scripts/start.sh
```

The first setup downloads Android SDK tools and the Google Play system image. It can take some time and uses substantial disk space.

If you create a new terminal later, export the password again before running `start.sh`. For convenience, you can put it in a shell session, but do not commit secrets to Git.

## Access

Open the Codespaces **Ports** tab. Keep all ports set to **Private**.

| Port | Service |
|---|---|
| 6080 | noVNC browser desktop: open `/vnc.html` |
| 5901 | VNC Viewer |
| 61208 | Glances system monitor |
| 7681 | Web terminal (HTTP basic auth) |

For VNC Viewer from your own computer, forward the port locally with GitHub CLI:

```bash
gh codespace ports forward 5901:5901
```

Then connect VNC Viewer to `127.0.0.1:5901`.

The web terminal uses username `myafk` and the value of `MYAFK_PASSWORD`.

## Android apps

- Google Play Store is included by the `google_apis_playstore` system image.
- Install Brave from Google Play after Android boots.
- Install Files by Google from Play Store for a familiar file manager.
- Optional Android alternatives: Aurora Store and F-Droid. Apple App Store is not available on Android.
- The browser terminal at port 7681 is the Codespace's Linux shell, not an Android terminal app. For Android shell debugging, use `adb shell` from the Codespaces terminal.

## Useful commands

```bash
# Check host, Android and forwarded services
./scripts/status.sh

# Install an APK from the Codespace filesystem
adb install /path/to/app.apk

# Open Android shell
adb shell

# View emulator log
tail -f .data/logs/emulator.log

# Stop emulator and services (data remains)
./scripts/stop.sh
```

## Persistence and backups

Android user data is stored in `.data/avd` and Android user configuration in `.data/android`. Codespace stop/start preserves the Codespace filesystem, but deleting the Codespace or allowing it to be automatically deleted can destroy this data. Back up important files separately. Avoid committing `.data/` to Git.

## Security

- Keep forwarded ports private.
- Use a long, unique `MYAFK_PASSWORD`.
- Do not expose VNC or the web terminal publicly.
- The web terminal grants shell access to the Codespace.
