#!/usr/bin/env bash
# Install the Umbraco sustainability rules and skills into a project.
# Copies AGENTS.md, CLAUDE.md and skills/. Never overwrites an existing
# AGENTS.md or CLAUDE.md. Offers to append instead.

set -euo pipefail

MARKER_START="<!-- umbraco-sustainability:start -->"
MARKER_END="<!-- umbraco-sustainability:end -->"
HEADING="# Umbraco sustainability rules"

usage() {
  cat <<'EOF'
Usage: install.sh [--target DIR] [--tools LIST] [--append] [--update-skills]

  --target DIR      Project folder to install into. Default: current folder.
  --tools LIST      Comma-separated: claude, copilot, codex. Asked if not given
                    (required when there is no terminal).
  --append          Allow appending to an existing AGENTS.md or CLAUDE.md.
                    Without it, the script asks, or skips when there is no terminal.
  --update-skills   Replace skill folders that already exist in the project.
  -h, --help        Show this help.

Skill folders by tool:
  claude   .claude/skills   (GitHub Copilot in VS Code also reads this folder)
  codex    .agents/skills   (GitHub Copilot also reads this folder)
  copilot  .github/skills   (used only when neither claude nor codex is chosen)
EOF
}

TARGET="$PWD"
TOOLS=""
APPEND=0
UPDATE_SKILLS=0

while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="${2:?--target needs a folder}"; shift 2 ;;
    --tools) TOOLS="${2:?--tools needs a list}"; shift 2 ;;
    --append) APPEND=1; shift ;;
    --update-skills) UPDATE_SKILLS=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ -f "$SRC/AGENTS.md" ] && [ -d "$SRC/skills" ] || { echo "Cannot find AGENTS.md and skills/ next to the scripts folder: $SRC" >&2; exit 1; }
[ -d "$TARGET" ] || { echo "Target folder does not exist: $TARGET" >&2; exit 1; }
TARGET="$(cd "$TARGET" && pwd)"

INTERACTIVE=0
[ -t 0 ] && INTERACTIVE=1

ask() {
  # ask "question" -> returns 0 for yes. No terminal means no.
  [ "$INTERACTIVE" -eq 1 ] || return 1
  local answer
  read -r -p "$1 [y/N] " answer
  case "$answer" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

if [ -z "$TOOLS" ]; then
  if [ "$INTERACTIVE" -eq 1 ]; then
    read -r -p "Which tools? Comma-separated from claude, copilot, codex: " TOOLS
  else
    echo "--tools is required when there is no terminal." >&2
    exit 2
  fi
fi

[ -n "$TOOLS" ] || { echo "No tools chosen. Use claude, copilot, codex." >&2; exit 2; }

has_tool() { case ",$TOOLS," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }

for t in ${TOOLS//,/ }; do
  case "$t" in claude|copilot|codex) ;; *) echo "Unknown tool: $t (use claude, copilot, codex)" >&2; exit 2 ;; esac
done

DONE=()
note() { DONE+=("$1"); }

# AGENTS.md
dest="$TARGET/AGENTS.md"
if [ ! -f "$dest" ]; then
  cp "$SRC/AGENTS.md" "$dest"
  note "created   AGENTS.md"
elif grep -qF "$MARKER_START" "$dest" || grep -qxF "$HEADING" "$dest"; then
  note "skipped   AGENTS.md (already has the sustainability rules)"
elif [ "$APPEND" -eq 1 ] || ask "AGENTS.md already exists. Append the sustainability rules to it?"; then
  { printf '\n%s\n' "$MARKER_START"; cat "$SRC/AGENTS.md"; printf '\n%s\n' "$MARKER_END"; } >> "$dest"
  note "appended  AGENTS.md (between markers, so you can remove it later)"
else
  note "skipped   AGENTS.md (exists; run again with --append to add the rules)"
fi

# CLAUDE.md
if has_tool claude; then
  dest="$TARGET/CLAUDE.md"
  if [ ! -f "$dest" ]; then
    cp "$SRC/CLAUDE.md" "$dest"
    note "created   CLAUDE.md"
  elif grep -qE '^@AGENTS\.md[[:space:]]*$' "$dest"; then
    note "skipped   CLAUDE.md (already imports AGENTS.md)"
  elif [ "$APPEND" -eq 1 ] || ask "CLAUDE.md already exists. Add the line @AGENTS.md to it? Claude Code ignores AGENTS.md when a CLAUDE.md exists."; then
    printf '\n@AGENTS.md\n' >> "$dest"
    note "appended  CLAUDE.md (@AGENTS.md)"
  else
    note "skipped   CLAUDE.md (exists; Claude Code will not read AGENTS.md until CLAUDE.md imports it)"
  fi
fi

# Skills
skill_dirs=()
has_tool claude && skill_dirs+=(".claude/skills")
has_tool codex && skill_dirs+=(".agents/skills")
if has_tool copilot && ! has_tool claude && ! has_tool codex; then
  skill_dirs+=(".github/skills")
elif has_tool copilot; then
  note "info      copilot: skills in the claude or codex folder are also read by GitHub Copilot"
fi

for rel in "${skill_dirs[@]}"; do
  mkdir -p "$TARGET/$rel"
  for skill in "$SRC"/skills/*/; do
    name="$(basename "$skill")"
    out="$TARGET/$rel/$name"
    if [ -e "$out" ]; then
      if [ "$UPDATE_SKILLS" -eq 1 ] || ask "$rel/$name already exists. Replace it?"; then
        rm -rf "$out"
        cp -R "$skill" "$out"
        note "replaced  $rel/$name"
      else
        note "skipped   $rel/$name (exists; use --update-skills to replace)"
      fi
    else
      cp -R "$skill" "$out"
      note "created   $rel/$name"
    fi
  done
done

echo "Target: $TARGET"
printf '%s\n' "${DONE[@]}"
