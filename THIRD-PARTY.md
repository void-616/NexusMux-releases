# Third-party software in NexusMux

These components belong to their authors and keep their own licences.

## FFmpeg (LGPL 2.1 or later)

This software uses libraries from the FFmpeg project under the LGPLv2.1.

- Libraries: libavformat, libavcodec, libavutil
- Version: 9.1, commit e31618adba855f74c5b838f156cfddf3b76d10f9
- Source: attached to each release
- Build script: build/ffmpeg/
- Licence: licenses/ffmpeg/

## Apache License 2.0

Licence: licenses/apache-2.0/

- AndroidX libraries, including Jetpack Compose, Material 3 and DataStore
- Material Symbols and Material Icons (Google)
- Kotlin standard library, kotlinx.coroutines, kotlinx.serialization and
  atomicfu (JetBrains)
- JetBrains annotations
- Dagger and Hilt (Google)
- Guava ListenableFuture (Google)
- Okio (Square)
- javax.inject and jakarta.inject
- JSpecify annotations
- FindBugs JSR-305 annotations

## Protocol Buffers (BSD 3-Clause)

A repackaged copy is included in AndroidX DataStore.
Licence: licenses/protobuf/
