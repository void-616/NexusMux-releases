# Building the FFmpeg libraries used by NexusMux

Needs Linux, the Android SDK with NDK 28.1.13356709, `make` and `curl`.

    export ANDROID_HOME=/path/to/android-sdk
    ./build-ffmpeg.sh

The libraries are written to `out/<abi>/`. The script downloads the FFmpeg
source, checks its SHA-256 and applies its own changes to the build settings.
