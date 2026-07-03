#!/usr/bin/env bash

set -euo pipefail

SKIP_CONFIRM=false
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skill"
SKILL_NAME="youtube-shorts-automation"
DEFAULT_SKILLS_DIR="$HOME/.agents/skills"
DEFAULT_INSTALL_PATH="$DEFAULT_SKILLS_DIR/$SKILL_NAME"

print_help() {
  echo "YouTube Shorts Automation Skill installer"
  echo ""
  echo "Usage: ./install.sh [OPTIONS]"
  echo ""
  echo "Options:"
  echo "  -y, --yes      Install with defaults without prompting"
  echo "  -h, --help     Show this help"
  echo ""
  echo "Default skill path:"
  echo "  $DEFAULT_INSTALL_PATH"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -y|--yes)
      SKIP_CONFIRM=true
      shift
      ;;
    -h|--help)
      print_help
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      print_help
      exit 1
      ;;
  esac
done

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Missing source directory: $SOURCE_DIR" >&2
  exit 1
fi

echo "YouTube Shorts Automation Skill"
echo ""
echo "This will install skill files to:"
echo "  $DEFAULT_INSTALL_PATH"
echo ""

if [[ "$SKIP_CONFIRM" != "true" ]]; then
  read -r -p "Proceed? [Y/n] " reply
  if [[ "$reply" =~ ^[Nn]$ ]]; then
    echo "Installation cancelled."
    exit 0
  fi
fi

mkdir -p "$DEFAULT_SKILLS_DIR"

if [[ -d "$DEFAULT_INSTALL_PATH" ]]; then
  backup_path="$DEFAULT_INSTALL_PATH.backup.$(date +%Y%m%d%H%M%S)"
  cp -R "$DEFAULT_INSTALL_PATH" "$backup_path"
  echo "Backed up existing skill to $backup_path"
  rm -rf "$DEFAULT_INSTALL_PATH"
fi

mkdir -p "$DEFAULT_INSTALL_PATH"
cp -R "$SOURCE_DIR"/. "$DEFAULT_INSTALL_PATH"/

echo ""
echo "Installed youtube-shorts-automation skill to:"
echo "  $DEFAULT_INSTALL_PATH"
echo ""
echo "Try:"
echo "  Teach me the full YouTube Shorts faceless automation workflow from scratch."
