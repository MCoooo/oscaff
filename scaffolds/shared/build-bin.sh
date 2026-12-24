#!/bin/sh
# Build this project. Usage: ./build.sh [debug|dev|release|help]
# Adds -collection:deps=deps automatically when a deps/ dir exists.
set -eu

usage() {
	cat <<'EOF'
Usage: ./build.sh [mode]

Modes:
  debug     (default) -debug -o:none
            No optimisation, full debug info. Fastest compile; use with a debugger.
  dev       -debug -o:minimal
            Light optimisation, still debuggable. Runs faster than debug and
            compiles much faster than release. Good day-to-day choice.
  release   -o:speed
            Full optimisation, no debug info. Slowest compile, fastest program.
  help      Show this help.

Output: bin/__EXE__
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
mkdir -p bin
echo "Building __EXE__ [$mode: $flags]"
# shellcheck disable=SC2086
odin build src $collections -out:bin/__EXE__ $flags
