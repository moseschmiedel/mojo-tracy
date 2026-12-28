# mojo-tracy

Mojo bindings for the [Tracy](https://github.com/wolfpld/tracy) profiler.

`mojo-tracy` provides a small Mojo module plus a native C++ shim around Tracy's client API. It supports CPU zones, messages, frame marks, plots, thread names, connection status, and a simple sleep helper for examples/tests.

## Features

- Scoped CPU zones with Mojo `with` support
- Optional function-name reflection via `Zone().scoped[function]()`
- Zone text and numeric values
- Tracy messages, optionally colored
- Frame marks, including named frames
- Numeric plots (`Float64` and `Int64`)
- Thread names and profiler connection checks
- CMake build that fetches Tracy `v0.15.0`
- Optional Tracy profiler build target
- Optional headless Tracy capture target

## Requirements

- [Pixi](https://pixi.sh/) for the provided development tasks
- CMake and a C++17 compiler for the native shim
- Mojo `1.0.0`, `1.1.0`, `1.2.0`, or `1.3.0`. The default Pixi environment
  uses `1.3.0`.

## Quick start

Build the native Tracy shim:

```bash
pixi run build-native
```

Run the included example:

```bash
pixi run example
```

The example waits up to five seconds for a Tracy profiler connection, emits zones/messages/plots for a short loop, and then exits.

To build the Tracy profiler from the fetched Tracy sources, use CMake 3.25
or later, a C++20 compiler, and Python 3. Tracy downloads its pinned Pandoc
version if needed.

```bash
pixi run build-profiler
```

Then launch the generated profiler binary from the CMake build tree, connect to the running example, and capture the trace.

To build Tracy's headless capture utility instead:

```bash
pixi run build-capture
```

`tracy-capture` writes a `.tracy` trace without the graphical profiler. Run
the capture utility while the example is waiting for a connection:

```bash
build-capture/_deps/tracy-build/capture/tracy-capture -o trace.tracy -s 5
```

## Using mojo-tracy in your own project

`mojo-tracy` is published to the [Mojo Forge](https://prefix.dev/channels/mojo-forge)
channel. Add the channel and the package to your project's `pixi.toml`
alongside Mojo:

```toml
[workspace]
channels = [
  "https://conda.modular.com/max",
  "https://prefix.dev/mojo-forge",
  "conda-forge",
]

[dependencies]
mojo = ">=1.0.0,<=1.3.0"
mojo-tracy = ">=2.1.0,<3"
```

The conda build produces a `mojo-tracy` package for each supported stable
compiler. Each package pins its `mojo-compiler` build so Pixi can select a
compatible `tracy.mojoc` for your environment. The native `mojotracy` library,
`tracy-profiler`, and `tracy-capture` come from the compiler-independent
`mojo-tracy-native` package, which `mojo-tracy` installs automatically.

Then import the Mojo module as usual:

```mojo
from tracy import Zone, frame_mark, message
```

Your executable must also link against the native `mojotracy` library provided by the package and define the `TRACY_ENABLED` compiler variable. For example:

```bash
pixi run mojo run \
  -Xlinker -lmojotracy \
  -DTRACY_ENABLED \
  main.mojo
```

If your linker does not automatically search the Pixi environment library directory, pass it explicitly:

```bash
pixi run mojo run \
  -Xlinker -L"$CONDA_PREFIX/lib" \
  -Xlinker -lmojotracy \
  -DTRACY_ENABLED \
  main.mojo
```

When `mojo-tracy` is installed as a Pixi dependency, the Tracy UI is installed into the Pixi environment too. Start it with:

```bash
pixi run tracy-profiler
```

The headless capture utility is installed alongside it. Start it while the
instrumented application is running, then open the saved trace in the profiler:

```bash
pixi run tracy-capture -o trace.tracy -s 5
pixi run tracy-profiler trace.tracy
```

## Using the module from source

Import from `src` and link against the native `mojotracy` library:

```bash
mojo run \
  -I src \
  -Xlinker -Lbuild \
  -Xlinker -lmojotracy \
  -DTRACY_ENABLED \
  examples/basic.mojo
```

On macOS, make sure the dynamic loader can find `libmojotracy`, for example:

```bash
DYLD_LIBRARY_PATH=build mojo run -I src -Xlinker -Lbuild -Xlinker -lmojotracy -DTRACY_ENABLED examples/basic.mojo
```

`pixi run package` builds a conda package for every supported compiler.
To build a single compiler variant, override the recipe's Mojo version:

```bash
pixi run rattler-build build --recipe recipe/recipe.yaml --output-dir build/conda \
  --channel https://conda.modular.com/max --channel conda-forge \
  --variant mojo_version=1.3.0
```

## Example

```mojo
from tracy import Zone, frame_mark, message, plot, set_thread_name


def work(i: Int):
    with Zone().scoped[work]() as zone:
        zone.text("doing work")
        zone.value(UInt64(i))
        message("inside work")


def main():
    set_thread_name("main")

    var i = 0
    while i < 10:
        work(i)
        plot("counter", Int64(i))
        frame_mark()
        i += 1
```

You can also name zones manually:

```mojo
with Zone(function_name="load data", color=0x44AAFF):
    message("loading")
```

## Public API

```mojo
set_thread_name(name: String)
message(text: String, color: Optional[UInt32] = None)
frame_mark()
frame_mark(name: String)
plot(name: String, value: Float64)
plot(name: String, value: Int64)
is_connected() -> Bool
sleep_ms(milliseconds: UInt32)
wait_for_connection(timeout_ms: UInt32 = 5000, poll_ms: UInt32 = 100) -> Bool
```

`Zone` supports:

- `with Zone(...)` for a scoped Tracy zone
- `Zone().scoped[function]()` to use Mojo reflection for the function name
- `zone.text(text: String)` to attach text to the active zone
- `zone.value(value: UInt64)` to attach a numeric value to the active zone
- `zone.end()` for manual early termination
- `Zone[enabled=False](...)` for a zone that compiles to a no-op, for example
  `comptime DetailZone = Zone[enabled=is_defined["MY_DETAIL_ZONES"]()]`

Every zone records a call stack of `TRACY_CALLSTACK` frames (10 in the
package build). Set `MOJO_TRACY_CALLSTACK` to another depth, or to `0` to
disable call stacks, when profiling frequently called functions: capturing a
call stack costs far more than the zone itself.

## License

MIT. See [`LICENSE`](LICENSE).
