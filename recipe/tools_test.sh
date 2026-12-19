#!/usr/bin/env bash
set -euxo pipefail

profiler_usage="$(tracy-profiler --help)"
grep -Fq "Usage:" <<<"${profiler_usage}"

capture_usage="$(tracy-capture 2>&1 || true)"
grep -Fq "Usage: capture" <<<"${capture_usage}"
