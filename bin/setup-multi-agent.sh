#!/usr/bin/env bash
# codex-obsidian skill installer
# Symlinks this repository's skills/ directory into Codex by default.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_DIR="$REPO_ROOT/skills"

if [ ! -d "$SKILLS_DIR" ]; then
  echo "ERROR: $SKILLS_DIR does not exist. Are you running this from codex-obsidian?" >&2
  exit 1
fi

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
GRAY='\033[0;37m'
NC='\033[0m'

link_if_missing() {
  local target="$1"
  local dest="$2"
  local agent_name="$3"

  mkdir -p "$(dirname "$dest")"

  if [ -L "$dest" ]; then
    local existing
    existing="$(readlink "$dest")"
    if [ "$existing" = "$target" ]; then
      echo -e "${GRAY}[$agent_name] already linked: $dest${NC}"
      return
    fi
    echo -e "${YELLOW}[$agent_name] symlink exists but points elsewhere: $dest -> $existing (skipping)${NC}"
    return
  fi

  if [ -e "$dest" ]; then
    echo -e "${YELLOW}[$agent_name] path exists and is not a symlink: $dest (skipping)${NC}"
    return
  fi

  ln -s "$target" "$dest"
  echo -e "${GREEN}[$agent_name] linked: $dest -> $target${NC}"
}

echo "codex-obsidian: skill installer"
echo "Repo: $REPO_ROOT"
echo

link_if_missing "$SKILLS_DIR" "$HOME/.codex/skills/codex-obsidian" "Codex"

if [ "${CODEX_OBSIDIAN_INSTALL_EXTRAS:-0}" = "1" ]; then
  link_if_missing "$SKILLS_DIR" "$HOME/.opencode/skills/codex-obsidian" "OpenCode"
  link_if_missing "$SKILLS_DIR" "$HOME/.gemini/skills/codex-obsidian" "Gemini"
fi

echo
echo -e "${GREEN}Done.${NC}"
echo "Verify in Codex by asking what skills are available, or by triggering /wiki."
echo "Set CODEX_OBSIDIAN_INSTALL_EXTRAS=1 to also link OpenCode and Gemini skill directories."
