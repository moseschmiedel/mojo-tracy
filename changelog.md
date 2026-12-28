# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/),

## [Unreleased]

## [2.1.1] - 2026-12-28

### Added

- The release workflow also publishes `mojo-tracy` and `mojo-tracy-native` to
  the [Mojo Forge](https://prefix.dev/channels/mojo-forge) channel with
  Sigstore attestations.

### Fixed

- `tracy-profiler` from the osx-arm64 package starts again when installed next
  to Mojo. It was linked against OpenSSL 4 without declaring the dependency,
  while Mojo's Python installs OpenSSL 3.

## [2.1.0] - 2026-12-19

### Added

- Build a conda package for Mojo `1.3.0`, pinned to that compiler build like
  the existing `1.0.0`–`1.2.0` packages. The default Pixi environment now uses
  Mojo `1.3.0`.

### Changed

- Split the conda recipe into two outputs. The new `mojo-tracy-native`
  package holds `libmojotracy`, `tracy-profiler`, and `tracy-capture` and is
  built once per platform; `mojo-tracy` now holds only the precompiled
  `tracy.mojoc` for its compiler and depends on `mojo-tracy-native`.
  Installing `mojo-tracy` still provides the library and tools, and adding a
  Mojo compiler no longer rebuilds Tracy.
- The conda build and the `build-native`, `build-profiler`, and
  `build-capture` tasks compile in parallel.

### Fixed

- The Mojo `1.0.0`–`1.2.0` packages no longer ship the compiler's
  `share/max/firstActivation` marker file.

## [2.0.0] - 2026-12-07

### Changed

- Updated the Tracy client, profiler, and capture utility to `v0.15.0`.
  Use the 0.15.0 profiler or capture utility to connect to the updated client.
- Build separate conda packages for Mojo `1.0.0`, `1.1.0`, and `1.2.0`.
  Each package pins the compiler build used to precompile `tracy.mojoc`.
  The recipe also supports local builds for Mojo `1.3.0.dev2026120405`.

## [1.3.0] - 2026-10-20

### Added

- `Zone[enabled]` parameter: a zone with `enabled=False` compiles to a no-op
  even with `TRACY_ENABLED`, so libraries can keep detailed zones behind their
  own compile-time switch.
- `MOJO_TRACY_CALLSTACK` environment variable sets the call stack depth
  recorded per zone at run time; `0` disables call stacks. The default remains
  the build's `TRACY_CALLSTACK` (10).

## [1.2.2] - 2026-10-12

### Fixed

- Linux packages are now built against a glibc 2.28 sysroot instead of the CI
  runner's system glibc. The 1.1.0–1.2.1 linux-64 builds were compiled with
  glibc 2.39 headers on `ubuntu-latest` and required `GLIBC_2.38`
  (`__isoc23_strtol` and friends), so `libmojotracy.so` failed to load on
  systems with older glibc such as RHEL 9 based HPC clusters (glibc 2.34).
  The package now declares `__glibc >=2.28`, so solvers refuse to install it
  on systems where it cannot load.
- macOS builds declare their C standard library baseline explicitly
  (`MACOSX_DEPLOYMENT_TARGET` 11.0) via the new `recipe/variants.yaml`.

## [1.2.1] - 2026-09-21

### Fixed

- Restricted the supported Mojo toolchain range to `>=1.0.0,<1.1`, preventing
  package resolution against incompatible Mojo 1.1 and later releases.

## [1.2.0] - 2026-09-19

### Added

- Package the `tracy-capture` headless trace-capture utility and provide a
  `pixi run build-capture` task for source builds.

### Fixed

- Build Tracy's profiler and fetched `pugixml` dependency with the defining
  headers for floating-point limit macros, restoring package builds with the
  pinned conda Clang toolchain.

## [1.1.0] - 2026-09-01

### Changed

- Updated the vendored Tracy dependency from `v0.13.1` to `v0.14.1`.
- `TRACY_CALLSTACK` is now set as a numeric callstack capture depth (`10`) instead of a boolean `ON`/`OFF` toggle, matching Tracy 0.14's CMake option, which changed `TRACY_CALLSTACK` from a boolean flag into a `CACHE STRING` depth value. Setting it as a `CACHE BOOL` leaked the literal value into the `TRACY_CALLSTACK` preprocessor define and broke compilation of `native/mojo_tracy.cpp`.

### Fixed

- `CMakeLists.txt` now migrates a pre-existing `TRACY_CALLSTACK` CMake cache entry from an older, boolean-typed build directory before re-declaring it as a numeric `CACHE STRING`. Previously, reconfiguring an existing (pre-`v0.14.1`) `build/` directory in place left the stale `TRACY_CALLSTACK:BOOL=ON` cache entry untouched (CMake's non-forcing `set()` does not overwrite an existing, differently-typed cache variable), which still broke compilation for anyone who didn't delete `build/` before rebuilding.

## [1.0.1] - 2026-09-01

### Fixed

- Tracy FFI calls no longer fail compilation when pulled into Mojo's comptime interpreter (e.g. via a caller's function result being forced into a comptime/parameter value); `Zone` and the other module-level FFI-calling functions now no-op instead of raising "unable to interpret call to unknown external function".
- Pinned the macOS build toolchain to Clang `<23`. Newer conda-forge Clang/libc++ builds report `__cpp_lib_atomic_ref` as defined without actually declaring `std::atomic_ref` for our deployment target, which broke the `osx-arm64` package build inside Tracy's vendored `PPQSort` dependency.

## [1.0.0] - 2026-08-19

### Changed

- Updated to Mojo `1.0.0` (>=1.0.0,<2).

## [0.7.1] - 2026-08-06

### Fixed

- Linker error of `tracy-profiler` under macOS: `libLTO.dylib not found`.

## [0.7.0] - 2026-08-06

### Changed

- Updated to Mojo `1.1.0.dev2026080606` (>=1.1.0.dev2026080606,<2).

## [0.6.0] - 2026-08-04

### Changed

- Updated to Mojo `1.0.0b3.dev2026080406` (>=1.0.0b3.dev2026080406,<2).

## [0.5.0] - 2026-08-03

### Changed

- Updated to Mojo `1.0.0b3.dev2026072806` (>=1.0.0b3.dev2026072806,<2).

## [0.4.0] - 2026-07-28

### Changed

- Updated to Mojo `1.0.0b3.dev2026072806` (>=1.0.0b3.dev2026072806,<2).

## [0.3.0] - 2026-07-22

### Changed

- Updated to Mojo `1.0.0b3.dev2026072206` (>=1.0.0b3.dev2026072206,<2).

## [0.2.0] - 2026-06-29

### Added

- Mojo functions are now No-Ops when Tracy is not enabled (`TRACY_ENABLE` is not defined).

## [0.1.0] - 2026-06-29

### Added

- Added Mojo bindings for Tracy CPU zones, messages, frames, plots, thread names, connection status, and sleep helpers.
- Added a `tracy` Mojo module with the `Zone` API and scoped function-name reflection support.
- Added native C++ Tracy shim library build support through CMake.
- Added Tracy profiler build support through the `build-profiler` Pixi task.
- Added a rattler-build recipe, package task, smoke test, and MIT license for packaging.

### Changed

- Renamed the public Mojo import from `mojo_tracy` to `tracy`.
- Replaced the manual Tracy checkout script with CMake `FetchContent` for Tracy `v0.13.1`.
- Pinned Mojo tooling to `1.0.0b3.dev2026062206` for the package recipe.
