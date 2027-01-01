<p align="center">
  <img src="docs/images/nexusmux-logo.png" width="160" alt="NexusMux logo">
</p>

<h1 align="center">NexusMux</h1>

<p align="center">A free Android app for adding, removing and editing the tracks in video files, without re-encoding.</p>

## Features

**Mux**
- Add, remove and reorder video, audio and subtitle tracks, including tracks from other files
- Edit track language and name, and the default and forced flags
- Delay audio or subtitle tracks, earlier or later
- Edit chapters and add attachments

**Inspect**
- A detailed report on a file and its tracks, which you can copy or save

**Merge**
- Join files end to end

Video and audio are copied as they are, so there is no quality loss. Output is saved as MKV.

## Screenshots

<p align="center">
  <img src="docs/images/screenshots/home.jpg" width="200" alt="Home">
  <img src="docs/images/screenshots/mux-sources.jpg" width="200" alt="Mux sources">
  <img src="docs/images/screenshots/mux-tracks.jpg" width="200" alt="Mux tracks">
  <img src="docs/images/screenshots/merge-sources.jpg" width="200" alt="Merge sources">
  <img src="docs/images/screenshots/merge-tracks.jpg" width="200" alt="Merge tracks">
  <img src="docs/images/screenshots/merge-output.jpg" width="200" alt="Merge output">
  <img src="docs/images/screenshots/settings.jpg" width="200" alt="Settings">
</p>

## Privacy

NexusMux does not ask for internet or storage access. It opens only the files you pick.

## Download

All files are also on the
[Releases page](https://github.com/void-616/NexusMux-releases/releases).

NexusMux needs Android 10 or newer.

| APK | For | Download |
|---|---|---|
| `arm64-v8a` | Most current phones | [Stable](https://github.com/void-616/NexusMux-releases/releases/download/v0.1.1/nexusmux-arm64-v8a-v0.1.1.apk) |
| `armeabi-v7a` | Older 32-bit phones | [Stable](https://github.com/void-616/NexusMux-releases/releases/download/v0.1.1/nexusmux-armeabi-v7a-v0.1.1.apk) |
| `x86_64` | Emulators and x86 devices | [Stable](https://github.com/void-616/NexusMux-releases/releases/download/v0.1.1/nexusmux-x86_64-v0.1.1.apk) |
| `universal` | All of the above, if you are unsure (larger) | [Stable](https://github.com/void-616/NexusMux-releases/releases/download/v0.1.1/nexusmux-universal-v0.1.1.apk) |

## Licence

NexusMux is free to use and closed source. See [LICENSE.txt](LICENSE.txt).

This software uses libraries from the FFmpeg project under the LGPLv2.1.
All third-party components are listed in [THIRD-PARTY.md](THIRD-PARTY.md), and
the source code that their licences require is attached to each release.
