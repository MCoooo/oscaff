#!/bin/sh
# Test this library. Usage: ./build.sh [debug|dev|release|help]
# Adds -collection:deps=deps automatically when a deps/ dir exists.
set -eu

usage() {
	cat <<'EOF'
Usage: ./build.sh [mode]
Builds and runs the library's tests (odin test src) in the chosen mode.

Modes:
  debug     (default) -debug -o:none
            No optimisation, full debug info. Fastest compile; use with a debugger.
  dev       -debug -o:minimal
            Light optimisation, still debuggable. Runs faster than debug and
            compiles much faster than release. Good day-to-day choice.
  release   -o:speed
            Full optimisation, no debug info. Checks the code under release
            optimisation (catches optimiser-sensitive bugs).
  help      Show this help.
EOF
}

mode="${1:-debug}"
case "$mode" in
debug) flags='-debug -o:none';;
dev) flags='-debug -o:minimal';;
release) flags='-o:speed';;
help | -h | --help) usage; exit 0;;
*) echo "build: unknown mode '$mode'" >&2; echo >&2; usage >&2; exit 1;;
esac

collections=""
if [ -d deps ]; then collections="-collection:deps=deps"; fi
echo "Testing __PROJECT__ [$mode: $flags]"
# shellcheck disable=SC2086
odin test src $collections $flags
