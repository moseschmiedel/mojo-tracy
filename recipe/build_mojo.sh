#!/usr/bin/env bash
set -euxo pipefail

# Precompile the Tracy Mojo module. The native library and tools come from
# the compiler-independent mojo-tracy-native output.
mkdir -p "${PREFIX}/lib/mojo"
mojo precompile src/tracy -o "${PREFIX}/lib/mojo/tracy.mojoc"

# Mojo 1.0-1.2 write a first-run marker into the active environment; keep it
# out of the package so it does not clash with the max package's files.
rm -f "${PREFIX}/share/max/firstActivation"
