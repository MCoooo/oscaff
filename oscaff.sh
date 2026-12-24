#!/bin/sh
# oscaff - scaffold a new Odin project from disk templates.
# Usage: oscaff.sh <name> [--type <t>] [--demo] [--lib] [--ref <ref>]
set -eu

OTUI_URL='https://github.com/MCoooo/otui.git'
OGUI_URL='https://github.com/MCoooo/ogui.git'

usage() {
	cat <<'EOF'
oscaff - scaffold a new Odin project from disk templates.

Usage: oscaff.sh <name> [options]

Options:
  -t, --type <type>   Project type: standard, raylib, otui, ogui
                      (default: standard; -type also accepted)
  --demo              Fancier showcase variant of the type
  --lib               Library instead of executable (ignores --type)
  --ref <ref>         Git ref for the otui/ogui dependency (default: main)
  -h, --help          Show this help

The entry file is named <name>.odin and placeholders __PROJECT__,
__PACKAGE__ and __EXE__ are substituted.

Requires ODIN_OSCAFF: the path to the scaffolds folder (the one
containing standard/, raylib/, otui/, ogui/ and shared/).

Examples:
  oscaff.sh game --type raylib     # game loop with init/update/draw
  oscaff.sh game --type raylib --demo
  oscaff.sh app --type otui        # terminal UI (fetches deps/otui)
  oscaff.sh my-lib --lib           # library + test file
EOF
}

name='' type='standard' type_given=0 demo=0 lib=0 ref=''
while [ $# -gt 0 ]; do
	case "$1" in
	-t | --type | -type)
		[ $# -ge 2 ] || { echo 'oscaff: --type needs a value (standard|raylib|otui|ogui)' >&2; exit 1; }
		type="$2"; type_given=1; shift 2;;
	--type=*)
		type="${1#--type=}"; type_given=1; shift;;
	--demo)
		demo=1; shift;;
	--lib)
		lib=1; shift;;
	--ref)
		[ $# -ge 2 ] || { echo 'oscaff: --ref needs a value' >&2; exit 1; }
		ref="$2"; shift 2;;
	--ref=*)
		ref="${1#--ref=}"; shift;;
	-h | --help | help)
		usage; exit 0;;
	-*)
		echo "oscaff: unknown option: $1" >&2; exit 1;;
	*)
		if [ -n "$name" ]; then echo "oscaff: unexpected argument: $1" >&2; exit 1; fi
		name="$1"; shift;;
	esac
done

if [ -z "$name" ]; then usage >&2; exit 1; fi
case "$name" in
'' | -* | *[!A-Za-z0-9_-]*)
	echo "oscaff: invalid project name '$name' (use letters, digits, - _)" >&2; exit 1;;
esac
case "$type" in
standard | raylib | otui | ogui) ;;
*) echo "oscaff: unknown type '$type' (want standard|raylib|otui|ogui)" >&2; exit 1;;
esac
if [ -e "$name" ]; then echo "oscaff: '$name' already exists" >&2; exit 1; fi

if [ "$lib" -eq 1 ]; then
	if [ "$type_given" -eq 1 ] && [ "$type" != 'standard' ]; then
		echo 'Note: --lib ignores --type; creating a standard library.'
	fi
	type='standard'
fi

# ODIN_OSCAFF must point at the scaffolds folder itself (holds standard/, shared/, ...).
scaffolds="${ODIN_OSCAFF:-}"
if [ -z "$scaffolds" ]; then
	echo 'oscaff: ODIN_OSCAFF is not set; point it at the scaffolds folder (the one containing standard/ and shared/)' >&2; exit 1
fi
if [ ! -d "$scaffolds/shared" ]; then
	echo "oscaff: ODIN_OSCAFF='$scaffolds' is not a scaffolds folder (no shared/ inside)" >&2; exit 1
fi

entry_test=''
if [ "$lib" -eq 1 ]; then
	if [ "$demo" -eq 1 ]; then src_file='lib-demo.odin'; test_file='lib-demo-test.odin'
	else src_file='lib.odin'; test_file='lib-test.odin'; fi
	entry="$scaffolds/standard/$src_file"
	entry_test="$scaffolds/standard/$test_file"
	build_bat="$scaffolds/shared/build-lib.bat"
	build_sh="$scaffolds/shared/build-lib.sh"
else
	if [ "$demo" -eq 1 ]; then src_file='bin-demo.odin'; else src_file='bin.odin'; fi
	entry="$scaffolds/$type/$src_file"
	build_bat="$scaffolds/shared/build-bin.bat"
	build_sh="$scaffolds/shared/build-bin.sh"
fi
case "$type" in
otui | ogui) ols='ols-deps.json';;
*) ols='ols.json';;
esac
ols_file="$scaffolds/shared/$ols"
gitignore_file="$scaffolds/shared/gitignore"

for f in "$entry" "$build_bat" "$build_sh" "$ols_file" "$gitignore_file"; do
	if [ ! -f "$f" ]; then echo "oscaff: missing scaffold file: $f" >&2; exit 1; fi
done
if [ "$lib" -eq 1 ] && [ ! -f "$entry_test" ]; then
	echo "oscaff: missing scaffold file: $entry_test" >&2; exit 1
fi

package=$(printf '%s' "$name" | tr '-' '_')
case "$package" in [0-9]*) package="_$package";; esac
exe=$(printf '%s' "$name" | tr '_' '-')

mkdir -p "$name/src" "$name/bin"
if [ "$lib" -eq 0 ]; then mkdir -p "$name/test"; fi

install_template() {
	# $1 = from, $2 = to. Names hold no sed-special chars (validated above).
	sed -e "s/__PROJECT__/$name/g" -e "s/__PACKAGE__/$package/g" -e "s/__EXE__/$exe/g" "$1" > "$2"
}

install_template "$entry" "$name/src/$name.odin"
if [ "$lib" -eq 1 ]; then install_template "$entry_test" "$name/src/${name}_test.odin"; fi
install_template "$build_bat" "$name/build.bat.tmp"
# cmd needs CRLF (labels/goto misparse with LF); some seds drop the CRs.
awk '{ sub(/\r$/, ""); printf "%s\r\n", $0 }' "$name/build.bat.tmp" > "$name/build.bat"
rm -f "$name/build.bat.tmp"
install_template "$build_sh" "$name/build.sh"
cp "$gitignore_file" "$name/.gitignore"
cp "$ols_file" "$name/ols.json"
chmod +x "$name/build.sh"

dep_url=''
if [ "$lib" -eq 0 ]; then
	case "$type" in
	otui) dep_url="$OTUI_URL";;
	ogui) dep_url="$OGUI_URL";;
	esac
fi
if command -v git >/dev/null 2>&1; then
	(
		cd "$name" && git init >/dev/null 2>&1
		if [ -n "$dep_url" ]; then
			dep_name=$(basename "$dep_url" .git)
			git rev-parse --verify HEAD >/dev/null 2>&1 || {
				git add . && git commit -m 'Initial commit before adding subtree' >/dev/null
			}
			if [ -n "$ref" ]; then refs="$ref"; else refs='main master HEAD'; fi
			ok=0
			for r in $refs; do
				echo "Trying to add $dep_url as subtree from ref '$r'..."
				# shellcheck disable=SC2086
				if git subtree add --prefix "deps/$dep_name" "$dep_url" "$r" --squash; then ok=1; break; fi
			done
			if [ "$ok" -eq 1 ]; then
				echo "Dependency $dep_name added."
			else
				echo "Note: could not fetch $dep_url automatically (offline?)."
				echo "Run from inside $name: git subtree add --prefix deps/$dep_name $dep_url main --squash"
			fi
		fi
	)
else
	echo 'Warning: git not found, skipping git initialization'
fi

if [ "$lib" -eq 1 ]; then kind='library'; else kind='executable'; fi
if [ "$demo" -eq 1 ]; then flavor="$type demo"; else flavor="$type"; fi
echo "Odin $kind project '$name' ($flavor) scaffolded."
echo "Next: cd $name"
echo 'Then: .\build.bat (Windows) or ./build.sh (sh)'
