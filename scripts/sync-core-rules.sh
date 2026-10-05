#!/usr/bin/env bash
# Rebuild the body of a "core rules" skill from the plugin's AGENTS.md.
# AGENTS.md is the source. The skill gives plugin-only users the same rules,
# because a plugin cannot load an always-on instructions file.
#
# Usage: scripts/sync-core-rules.sh <plugin-folder> <skill-name>
#   scripts/sync-core-rules.sh plugins/umbraco-sustainability sustainability-core-rules

set -euo pipefail

plugin="${1:?plugin folder}"
skill="${2:?skill name}"
file="$plugin/skills/$skill/SKILL.md"

[ -f "$plugin/AGENTS.md" ] || { echo "Missing $plugin/AGENTS.md" >&2; exit 1; }
[ -f "$file" ] || { echo "Missing $file (create it with frontmatter first)" >&2; exit 1; }

# Keep the frontmatter (up to and including the second --- line), then add a blank line and AGENTS.md.
frontmatter="$(awk '/^---$/ {n++} {print} n==2 {exit}' "$file")"
{ printf '%s\n\n' "$frontmatter"; cat "$plugin/AGENTS.md"; } > "$file.tmp"
mv "$file.tmp" "$file"
echo "Updated $file"
