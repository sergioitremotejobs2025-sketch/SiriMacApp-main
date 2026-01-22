#!/usr/bin/env bash
set -euo pipefail

# Install a built .app bundle to Applications
# Defaults:
#   - Source: <repo_root>/SiriMacApp.app
#   - Destination: ~/Applications (use --system for /Applications)
# Options:
#   --user            Install into ~/Applications (default)
#   --system          Install into /Applications (requires sudo)
#   --src PATH        Path to the .app bundle to install
#   --name NAME.app   Override installed bundle name (default from src basename)
#   --open            Open the app after installing
#   -h, --help        Show help

print_usage() {
  cat <<EOF
Usage: $(basename "$0") [--user|--system] [--src PATH] [--name NAME.app] [--open]

Installs a macOS app bundle into Applications.

Options:
  --user            Install into ~/Applications (default)
  --system          Install into /Applications (requires sudo)
  --src PATH        Path to the .app bundle to install
  --name NAME.app   Override installed bundle name (default: basename of --src)
  --open            Open the app after installing
  -h, --help        Show this message
EOF
}

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Defaults
install_scope="user"
src_app="${REPO_ROOT}/SiriMacApp.app"
open_after=false
name_override=""

while [[ ${1:-} =~ ^- ]]; do
  case "$1" in
    --user)
      install_scope="user"; shift ;;
    --system)
      install_scope="system"; shift ;;
    --src)
      [[ $# -ge 2 ]] || { echo "Error: --src requires a path" >&2; exit 2; }
      src_app="$2"; shift 2 ;;
    --name)
      [[ $# -ge 2 ]] || { echo "Error: --name requires a value" >&2; exit 2; }
      name_override="$2"; shift 2 ;;
    --open)
      open_after=true; shift ;;
    -h|--help)
      print_usage; exit 0 ;;
    --)
      shift; break ;;
    *)
      echo "Unknown option: $1" >&2
      print_usage
      exit 2 ;;
  esac
done

if [[ ! -d "$src_app" ]]; then
  echo "Error: Source app not found: $src_app" >&2
  exit 1
fi

src_basename="$(basename "$src_app")"
dest_name="${name_override:-$src_basename}"

if [[ "$install_scope" == "system" ]]; then
  dest_dir="/Applications"
  dest_path="${dest_dir}/${dest_name}"
  rm_cmd_prefix="sudo"
  copy_cmd_prefix="sudo"
  xattr_cmd_prefix="sudo"
else
  dest_dir="$HOME/Applications"
  dest_path="${dest_dir}/${dest_name}"
  rm_cmd_prefix=""
  copy_cmd_prefix=""
  xattr_cmd_prefix=""
fi

echo "Installing: $src_app"
echo "Destination: $dest_path"

mkdir -p "$dest_dir"

if [[ -e "$dest_path" ]]; then
  echo "Removing existing: $dest_path"
  ${rm_cmd_prefix:+$rm_cmd_prefix }rm -rf "$dest_path"
fi

echo "Copying app (ditto) ..."
${copy_cmd_prefix:+$copy_cmd_prefix }ditto "$src_app" "$dest_path"

echo "Clearing quarantine attributes ..."
set +e
${xattr_cmd_prefix:+$xattr_cmd_prefix }xattr -dr com.apple.quarantine "$dest_path" >/dev/null 2>&1
set -e

echo "Installed: $dest_path"

if $open_after; then
  echo "Opening app ..."
  open "$dest_path"
fi

echo "Done."


