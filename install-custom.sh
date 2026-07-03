#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skill"
SKILL_NAME="youtube-shorts-automation"

print_help() {
  echo "YouTube Shorts Automation Skill custom installer"
  echo ""
  echo "Usage: ./install-custom.sh"
  echo ""
  echo "Choose a personal, project, or custom skills directory."
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  print_help
  exit 0
fi

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Missing source directory: $SOURCE_DIR" >&2
  exit 1
fi

echo "YouTube Shorts Automation Skill custom install"
echo ""
echo "Select installation location:"
echo "  1) Personal skills: ~/.agents/skills"
echo "  2) Personal skills: ~/.claude/skills"
echo "  3) Current project: ./.agents/skills"
echo "  4) Current project: ./.claude/skills"
echo "  5) Custom path"
echo "  6) Cancel"
echo ""

read -r -p "Choice [1-6]: " choice

case "$choice" in
  1)
    INSTALL_BASE="$HOME/.agents/skills"
    ;;
  2)
    INSTALL_BASE="$HOME/.claude/skills"
    ;;
  3)
    INSTALL_BASE="./.agents/skills"
    ;;
  4)
    INSTALL_BASE="./.claude/skills"
    ;;
  5)
    read -r -p "Enter skills directory path: " INSTALL_BASE
    if [[ -z "$INSTALL_BASE" ]]; then
      echo "Custom path cannot be empty." >&2
      exit 1
    fi
    ;;
  6)
    echo "Installation cancelled."
    exit 0
    ;;
  *)
    echo "Invalid choice." >&2
    exit 1
    ;;
esac

INSTALL_PATH="$INSTALL_BASE/$SKILL_NAME"

echo ""
echo "Install skill to:"
echo "  $INSTALL_PATH"
echo ""
read -r -p "Proceed? [y/N] " reply
if [[ ! "$reply" =~ ^[Yy]$ ]]; then
  echo "Installation cancelled."
  exit 0
fi

mkdir -p "$INSTALL_BASE"

if [[ -d "$INSTALL_PATH" ]]; then
  read -r -p "Existing skill found. Overwrite? [y/N] " overwrite
  if [[ ! "$overwrite" =~ ^[Yy]$ ]]; then
    echo "Installation cancelled."
    exit 0
  fi
  backup_path="$INSTALL_PATH.backup.$(date +%Y%m%d%H%M%S)"
  cp -R "$INSTALL_PATH" "$backup_path"
  echo "Backed up existing skill to $backup_path"
  rm -rf "$INSTALL_PATH"
fi

mkdir -p "$INSTALL_PATH"
cp -R "$SOURCE_DIR"/. "$INSTALL_PATH"/

echo ""
echo "Installed youtube-shorts-automation skill to:"
echo "  $INSTALL_PATH"
