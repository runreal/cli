#!/bin/sh
# Installs the runreal CLI, a single binary, on macOS (Apple silicon) and Linux (x64, arm64).
#   curl -fsSL https://raw.githubusercontent.com/runreal/cli/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/runreal/cli/main/install.sh | sh -s -- 2.0.0 --yes
# Copyright 2025-2026 runreal. MIT license.
set -eu

repo_url="${RUNREAL_DOWNLOAD_URL:-https://github.com/runreal/cli/releases}"
install_dir="${RUNREAL_INSTALL:-$HOME/.runreal}"
bin_dir="$install_dir/bin"
version=""
modify_path=ask

usage() {
	cat <<USAGE
Installs runreal into $bin_dir.

Usage: install.sh [version] [options]

  version            A release such as 2.0.0 (default: the latest release)
  -y, --yes          Add runreal to PATH without asking
  --no-modify-path   Leave PATH alone
  -h, --help         Print this help

RUNREAL_INSTALL sets the install folder (default: ~/.runreal).
Node.js 22.12 or newer can install the same CLI with: npm install -g @runreal/cli
USAGE
}

fail() {
	echo "error: $*" >&2
	exit 1
}

for arg in "$@"; do
	case "$arg" in
	-h | --help) usage; exit 0 ;;
	-y | --yes) modify_path=yes ;;
	--no-modify-path) modify_path=no ;;
	-*) fail "unknown option $arg (see --help)" ;;
	*)
		[ -z "$version" ] || fail "more than one version given"
		version="$arg"
		;;
	esac
done

version="${version#v}"
case "$version" in
1 | 1.*)
	echo "runreal $version is the 1.x CLI. Install it with:" >&2
	echo "  curl -fsSL https://raw.githubusercontent.com/runreal/cli/1.x/install.sh | sh -s -- v$version" >&2
	exit 1
	;;
esac

case "$(uname -s) $(uname -m)" in
"Darwin arm64") target=darwin-arm64 ;;
"Linux x86_64" | "Linux amd64") target=linux-x64 ;;
"Linux aarch64" | "Linux arm64") target=linux-arm64 ;;
"Darwin x86_64") fail "there is no runreal binary for Intel Macs; install it with npm: npm install -g @runreal/cli" ;;
MINGW* | MSYS* | CYGWIN* | Windows_NT*) fail "on Windows, run in PowerShell: irm https://raw.githubusercontent.com/runreal/cli/main/install.ps1 | iex" ;;
*) fail "there is no runreal binary for $(uname -s) $(uname -m); with Node.js 22.12+, run: npm install -g @runreal/cli" ;;
esac

archive="runreal-$target.tar.gz"
if [ -z "$version" ]; then
	base="$repo_url/latest/download"
else
	base="$repo_url/download/v$version"
fi

if command -v sha256sum >/dev/null 2>&1; then
	sha256() { sha256sum "$1" | cut -d' ' -f1; }
elif command -v shasum >/dev/null 2>&1; then
	sha256() { shasum -a 256 "$1" | cut -d' ' -f1; }
else
	fail "neither sha256sum nor shasum is installed, so the download cannot be checked"
fi
command -v curl >/dev/null 2>&1 || fail "curl is not installed"
command -v tar >/dev/null 2>&1 || fail "tar is not installed"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT INT TERM

echo "Downloading runreal ${version:-(latest)} for $target"
curl -fsSL --retry 3 -o "$tmp/SHA256SUMS" "$base/SHA256SUMS" || fail "could not download $base/SHA256SUMS"
curl -fL --retry 3 --progress-bar -o "$tmp/$archive" "$base/$archive" || fail "could not download $base/$archive"

want="$(awk -v f="$archive" '$2 == f || $2 == "*" f { print $1 }' "$tmp/SHA256SUMS")"
[ -n "$want" ] || fail "SHA256SUMS has no entry for $archive"
have="$(sha256 "$tmp/$archive")"
[ "$want" = "$have" ] || fail "$archive does not match SHA256SUMS (want $want, got $have)"

tar -xzf "$tmp/$archive" -C "$tmp"
[ -f "$tmp/runreal" ] || fail "$archive does not contain runreal"
mkdir -p "$bin_dir"
chmod 755 "$tmp/runreal"
mv -f "$tmp/runreal" "$bin_dir/.runreal.new"
mv -f "$bin_dir/.runreal.new" "$bin_dir/runreal"

if ! installed="$(RUNREAL_PATH_CHECK=0 "$bin_dir/runreal" --version --no-json 2>&1)"; then
	# The Node.js inside needs libatomic on Linux, which slim and CI images often leave out.
	missing="$(ldd "$bin_dir/runreal" 2>/dev/null | awk '/not found/ { print $1 }' | tr '\n' ' ')"
	case "$missing" in
	*libatomic*) fail "runreal is in $bin_dir but needs libatomic. Install it (apt-get install libatomic1 or dnf install libatomic) and run runreal --version" ;;
	?*) fail "runreal is in $bin_dir but this system lacks: $missing" ;;
	*) fail "runreal is in $bin_dir but does not run: $installed" ;;
	esac
fi
echo "Installed runreal $installed to $bin_dir/runreal"

on_path() {
	case ":$PATH:" in *":$bin_dir:"*) return 0 ;; *) return 1 ;; esac
}

add_to_path() {
	shell_name="$(basename "${SHELL:-sh}")"
	case "$shell_name" in
	fish)
		mkdir -p "$HOME/.config/fish/conf.d"
		printf 'fish_add_path "%s"\n' "$bin_dir" >"$HOME/.config/fish/conf.d/runreal.fish"
		echo "Added $bin_dir to PATH in ~/.config/fish/conf.d/runreal.fish"
		return
		;;
	zsh) rc_files="$HOME/.zshrc" ;;
	bash) rc_files="$HOME/.bashrc"; [ "$(uname -s)" = Darwin ] && rc_files="$rc_files $HOME/.bash_profile" ;;
	*) rc_files="$HOME/.profile" ;;
	esac
	for rc in $rc_files; do
		if [ -f "$rc" ] && grep -q "$bin_dir" "$rc"; then
			continue
		fi
		# shellcheck disable=SC2016 # $PATH expands when the shell reads the rc file
		printf '\n# runreal\nexport PATH="%s:$PATH"\n' "$bin_dir" >>"$rc"
		echo "Added $bin_dir to PATH in $rc"
	done
	echo "Open a new terminal, or run: export PATH=\"$bin_dir:\$PATH\""
}

if ! on_path; then
	if [ "$modify_path" = ask ] && [ -r /dev/tty ] && [ -w /dev/tty ]; then
		printf 'Add %s to your PATH? [y/N] ' "$bin_dir" >/dev/tty
		read -r answer </dev/tty || answer=""
		case "$answer" in y | Y | yes) modify_path=yes ;; *) modify_path=no ;; esac
	fi
	if [ "$modify_path" = yes ]; then
		add_to_path
	else
		echo "Add runreal to your PATH with: export PATH=\"$bin_dir:\$PATH\""
	fi
fi

echo "Run 'runreal setup' to sign in and set up a product."
