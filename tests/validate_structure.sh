#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

required_files=(
  "README.md"
  "LICENSE"
  "CLAUDE.md"
  "SUBMISSION.md"
  "install.sh"
  "install-custom.sh"
  "skill/SKILL.md"
  "skill/channel-foundation.md"
  "skill/niche-research.md"
  "skill/scripting.md"
  "skill/voiceover-audio.md"
  "skill/visuals-editing.md"
  "skill/thumbnails-titles.md"
  "skill/upload-schedule.md"
  "skill/monetization-safety.md"
  "skill/analytics-scaling.md"
  "skill/resources.md"
  "agents/channel-strategist.md"
  "agents/research-script-operator.md"
  "agents/production-editor.md"
  "agents/monetization-safety-coach.md"
  "commands/channel-warmup.md"
  "commands/research-bank.md"
  "commands/script-batch.md"
  "commands/shorts-production.md"
  "commands/monetization-audit.md"
  "rules/shorts-originality.md"
  "evals/evals.json"
)

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

for file in "${required_files[@]}"; do
  [[ -f "$ROOT_DIR/$file" ]] || fail "Missing $file"
done

grep -q "^name: youtube-shorts-automation$" "$ROOT_DIR/skill/SKILL.md" || fail "SKILL.md missing skill name"
grep -q "^description:" "$ROOT_DIR/skill/SKILL.md" || fail "SKILL.md missing description"
grep -q "^user-invocable: true$" "$ROOT_DIR/skill/SKILL.md" || fail "SKILL.md missing user-invocable"

bash -n "$ROOT_DIR/install.sh"
bash -n "$ROOT_DIR/install-custom.sh"
bash -n "$ROOT_DIR/tests/validate_structure.sh"

bad_patterns=(
  "Co-""Authored-By:"
  "noreply@""anthropic.com"
  "Anth""ropic"
  "Co""dex"
)

for pattern in "${bad_patterns[@]}"; do
  if grep -RInF "$pattern" "$ROOT_DIR" >/tmp/youtube_shorts_skill_banned.txt; then
    cat /tmp/youtube_shorts_skill_banned.txt >&2
    fail "Banned attribution string found"
  fi
done

while IFS= read -r link; do
  target="${link#](}"
  target="${target%)}"
  if [[ "$target" == http* || "$target" == \#* ]]; then
    continue
  fi
  if [[ "$target" == *.md ]]; then
    [[ -f "$ROOT_DIR/skill/$target" ]] || fail "Broken skill link: $target"
  fi
done < <(grep -oE '\]\([^)]+\.md\)' "$ROOT_DIR/skill/SKILL.md" || true)

echo "OK: youtube-shorts-automation-skill structure is valid"
