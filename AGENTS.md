# AGENTS.md

Guidance for LLM coding agents working in this repository.

## Project overview

`mojo-tracy` provides Mojo bindings for the Tracy profiler.

Main components:

- `src/tracy/` - public Mojo API and FFI declarations
- `native/mojo_tracy.cpp` - C++ shim around Tracy's client API
- `examples/basic.mojo` - example program used for manual validation
- `tests/` - standalone Mojo test files (compile/run via `pixi run`)
- `recipe/` - rattler-build package recipe and smoke test
- `CMakeLists.txt` - native build; fetches Tracy via CMake `FetchContent`
- `pixi.toml` - development tasks and pinned Mojo toolchain

## Development environment

Use Pixi tasks when possible:

```bash
pixi run build-native
pixi run example
pixi run build-profiler
pixi run build-capture
pixi run package
```

The workspace currently targets `osx-arm64` and pins Mojo in `pixi.toml`. Do not casually update the Mojo version; if you do, update all matching pins in packaging files and note it in `changelog.md`.

## Build and validation checklist

For most changes:

1. Run `pixi run build-native`.
2. If Mojo API or examples changed, run `pixi run example`.
3. If a change touches `comptime if`/`__is_run_in_comptime_interpreter` guards or FFI call sites in `src/tracy/__init__.mojo`, run `pixi run test-comptime`.
4. If packaging changed, run `pixi run package`.
5. If profiler or capture packaging or CMake options changed, run `pixi run build-profiler` and `pixi run build-capture`.

When running programs from source, remember that Mojo code must link against the native library:

```bash
mojo run -I src -Xlinker -Lbuild -Xlinker -lmojotracy examples/basic.mojo
```

On macOS, dynamic loading may require:

```bash
DYLD_LIBRARY_PATH=build mojo run -I src -Xlinker -Lbuild -Xlinker -lmojotracy examples/basic.mojo
```

## Mojo code guidelines

- Keep the public API in `src/tracy/__init__.mojo` small and idiomatic.
- Keep low-level FFI declarations in `src/tracy/_ffi/`.
- If an exported C++ function is added, update both:
  - `native/mojo_tracy.cpp`
  - `src/tracy/_ffi/__init__.mojo`
- Preserve exact ABI names for `external_call[...]` entries.
- Prefer safe, simple Mojo wrappers over exposing FFI details to users.
- Ensure examples import from `tracy`, not internal modules.

## Native C++ guidelines

- Tracy is fetched by CMake; do not vendor Tracy sources into this repository.
- Keep exported functions inside `extern "C"` and mark them with `MT_EXPORT`.
- Use stable primitive ABI types for Mojo FFI (`uint64_t`, `uint32_t`, `int32_t`, `size_t`, pointers).
- Be careful with string lifetimes. Named Tracy objects may require interned/static strings; use the existing string storage pattern where needed.
- Keep the library target name as `mojotracy` unless intentionally making a breaking change.

## Packaging guidelines

If package metadata changes, keep these files consistent:

- `pixi.toml`
- `recipe/recipe.yaml`
- `changelog.md`
- `README.md` if user-facing behavior changes

The recipe has two outputs:

- `mojo-tracy-native` (built once per platform, `recipe/build_native.sh`):
  `libmojotracy`, `bin/tracy-profiler`, `bin/tracy-capture`
- `mojo-tracy` (one per `mojo_version` in `recipe/variants.yaml`,
  `recipe/build_mojo.sh`): precompiled `lib/mojo/tracy.mojoc`, depending
  exactly on its `mojo-compiler` and on `mojo-tracy-native`

Keep `mojo_version` out of the native output so it is not rebuilt per compiler.

The package smoke test in `recipe/smoke_test.sh` should remain minimal and should verify import, linking, zones, messages, and frame marks. `recipe/tools_test.sh` checks that the Tracy tools start.

## Documentation guidelines

- Update `README.md` for user-facing API, build, installation, or packaging changes.
- Update `changelog.md` for notable changes.
- Mention that downstream users must link against `mojotracy` when using the Mojo module.
- Mention that `tracy-profiler` and `tracy-capture` can be run with `pixi run` when installed as Pixi dependencies.

## Repository hygiene

- Do not commit generated build outputs (`build/`, `output/`, `.pixi/`).
- Avoid broad rewrites unless necessary.
- Prefer focused, reviewable changes.
- Keep examples short and runnable.
- Do not introduce new dependencies without a clear reason.

## Commit messages

Follow Conventional Commits for commit messages:

```text
<type>(optional scope): <description>
```

Common types include `feat`, `fix`, `docs`, `refactor`, `test`, `build`, and `chore`.

Examples:

```text
docs: add downstream usage instructions
fix(ffi): preserve Tracy string lifetimes
build(recipe): install tracy-profiler in package
```

## Agent skills

### Issue tracker

Issues live in GitHub Issues on `moseschmiedel/mojo-tracy`, managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default triage labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
