#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# Hermetic marker state — otherwise leftover acks from a previous run can make a
# later run pass spuriously.
TMPDIR="$(mktemp -d "${TMPDIR:-/tmp}/hook-tests.XXXXXX")"
export TMPDIR
trap 'rm -rf "$TMPDIR"' EXIT

run_guard() {
  ./guard-write.sh <<<"$1"
}

run_record() {
  ./record-skill-read.sh <<<"$1"
}

run_clear() {
  ./clear-skill-read.sh <<<"$1"
}

session='test-session'
repo='/repo'
code_write='{"conversation_id":"'"$session"'","cwd":"'"$repo"'","tool_name":"Edit","tool_input":{"file_path":"src/index.ts"}}'
readme_write='{"conversation_id":"'"$session"'","cwd":"'"$repo"'","tool_name":"Write","tool_input":{"file_path":"README.md"}}'
read_skill='{"conversation_id":"'"$session"'","tool_name":"Read","tool_input":{"path":"/cache/writing-conventions/skills/writing-conventions/SKILL.md"}}'

echo 'block README.md write without writing-conventions read'
if run_guard "$readme_write"; then
  echo 'expected block'
  exit 1
fi

echo 'allow code write without skill read'
run_guard "$code_write"

echo 'record writing-conventions read'
run_record "$read_skill"

echo 'allow README.md write after skill read'
run_guard "$readme_write"

echo 'clear on session end'
run_clear '{"conversation_id":"'"$session"'"}'

echo 'block README.md again after session end'
if run_guard "$readme_write"; then
  echo 'expected block'
  exit 1
fi

transcript='/tmp/claude/transcripts/session.jsonl'
transcript_write='{"transcript_path":"'"$transcript"'","cwd":"'"$repo"'","tool_name":"Write","tool_input":{"file_path":"README.md"}}'
transcript_read='{"transcript_path":"'"$transcript"'","tool_name":"Read","tool_input":{"path":"/cache/writing-conventions/skills/writing-conventions/SKILL.md"}}'

echo 'record skill read keyed by transcript path'
run_record "$transcript_read"
run_guard "$transcript_write"
run_clear '{"transcript_path":"'"$transcript"'"}'

anon_write='{"cwd":"'"$repo"'","tool_name":"Write","tool_input":{"file_path":"README.md"}}'
anon_read='{"cwd":"'"$repo"'","tool_name":"Read","tool_input":{"path":"/cache/writing-conventions/skills/writing-conventions/SKILL.md"}}'

echo 'block writes without session identity until the skill is read'
if run_guard "$anon_write"; then
  echo 'expected block'
  exit 1
fi

echo 'allow writes without session identity after the skill is read (cwd fallback)'
run_record "$anon_read"
run_guard "$anon_write"
run_clear '{"cwd":"'"$repo"'"}'

echo 'block writes without session identity again after session end'
if run_guard "$anon_write"; then
  echo 'expected block'
  exit 1
fi

# --- path scoping -----------------------------------------------------------
# The gate applies to prose files in the project. Agent-owned state (plans,
# memory, session scratch) and paths outside the project must never be gated.

scoped='scope-session'
write_at() {
  echo '{"conversation_id":"'"$scoped"'","cwd":"'"$1"'","tool_name":"Write","tool_input":{"file_path":"'"$2"'"}}'
}

allow_guard() {
  if ! run_guard "$(write_at "$1" "$2")"; then
    echo "expected guard-write allow: $2"
    exit 1
  fi
}

echo 'allow plan files under the user-level .claude tree'
allow_guard "$repo" "$HOME/.claude/plans/some-plan.md"

echo 'allow plan files under a repo-local .claude tree'
allow_guard "$repo" "$repo/.claude/plans/some-plan.md"

echo 'allow memory files'
allow_guard "$repo" "$HOME/.claude/projects/-repo/memory/notes.md"

echo 'allow an unknown .claude subdirectory'
allow_guard "$repo" "$repo/.claude/output-styles/concise.md"

echo 'allow scratch writes under TMPDIR'
allow_guard "$repo" "$TMPDIR/scratchpad/notes.md"

echo 'allow writes outside the project'
allow_guard "$repo" '/other/project/README.md'

echo 'allow non-prose project files'
for scoped_path in "$repo/src/index.ts" "$repo/package.json" "$repo/docs/diagram.svg" "$repo/notes.md.bak" \
                   "$repo/requirements.txt" "$repo/requirements-dev.txt" "$repo/constraints.txt" \
                   "$repo/CMakeLists.txt" "$repo/public/robots.txt" "$repo/tests/fixtures/expected.txt" \
                   "$repo/src/__fixtures__/input.md" "$repo/pkg/testdata/golden.txt" \
                   "$repo/src/__snapshots__/view.md" "$repo/requirements/dev.txt" \
                   "$repo/py/Requirements/base.txt"; do
  allow_guard "$repo" "$scoped_path"
done

echo 'allow agent instruction files, skills, commands and agent definitions'
for scoped_path in "$repo/AGENTS.md" "$repo/CLAUDE.md" "$repo/packages/api/AGENTS.md" "$repo/agents.md" \
                   "$repo/Claude.md" "$repo/.agents/skills/x/SKILL.md" "$repo/.agents/skills/x/reference.md" \
                   "$repo/.agents/rules/x.md" "$repo/.claude/skills/x/SKILL.md" "$repo/.claude/agents/x.md" \
                   "$repo/.claude/commands/x.md" "$repo/.claude/rules/x.md" "$repo/.cursor/rules/x.md" \
                   "$repo/plugins/x/skills/y/examples.md" "$repo/plugins/x/agents/y.md" \
                   "$repo/plugins/x/commands/y.md" "$repo/docs/../skills/x/README.md" 'skills/x/README.md'; do
  allow_guard "$repo" "$scoped_path"
done

echo 'block prose files in the project'
for scoped_path in "$repo/README.md" "$repo/docs/guide.mdx" "$repo/CHANGELOG.MD" "$repo/notes.txt" \
                   "$repo/LICENSE.txt" "$repo/packages/api/README.md" "$repo/docs/AGENTS-guide.md" \
                   "$repo/docs/MY-SKILL.md" "$repo/docs/SKILL.md.txt" "$repo/myskills/notes.md" \
                   "$repo/docs/requirements.md" "$repo/docs/fixtures-guide.md" "$repo/docs/Agents/overview.md" \
                   "$repo/Commands/README.md" "$repo/tests/Fixtures/notes.md" "$repo/skills/../README.md" \
                   "$repo/fixtures/../docs/guide.md" "$repo/requirements/README.md" "$repo/README.markdown" \
                   "$repo/docs/guide.rst" "$repo/docs/guide.adoc" "$repo/docs/commands/deploy.md" \
                   "$repo/docs/agents/overview.md"; do
  if run_guard "$(write_at "$repo" "$scoped_path")"; then
    echo "expected block: $scoped_path"
    exit 1
  fi
done

# --- Skill tool satisfies a gate --------------------------------------------

echo 'Skill tool satisfies the writing-conventions gate'
run_record '{"conversation_id":"skill-writing","cwd":"'"$repo"'","tool_name":"Skill","tool_input":{"skill":"writing-conventions:writing-conventions"}}'
if ! run_guard '{"conversation_id":"skill-writing","cwd":"'"$repo"'","tool_name":"Write","tool_input":{"file_path":"'"$repo"'/README.md"}}'; then
  echo 'expected allow after writing-conventions Skill'
  exit 1
fi

# --- fail-closed behaviour --------------------------------------------------
# A path the guard cannot place must keep gating.

echo 'block a relative prose file when cwd is absent'
if run_guard '{"conversation_id":"unresolved","tool_name":"Write","tool_input":{"file_path":"README.md"}}'; then
  echo 'expected block'
  exit 1
fi

echo 'directory exemptions do not apply to an unplaced path'
for unplaced_path in '/work/skills/app/README.md' '/work/fixtures/app/notes.txt' \
                     'skills/../README.md' 'fixtures/../docs/guide.md'; do
  if run_guard '{"conversation_id":"unresolved","tool_name":"Write","tool_input":{"file_path":"'"$unplaced_path"'"}}'; then
    echo "expected block: $unplaced_path"
    exit 1
  fi
done

echo 'filename exemptions still apply to an unplaced path'
for unplaced_path in '/work/AGENTS.md' '/work/requirements.txt'; do
  if ! run_guard '{"conversation_id":"unresolved","tool_name":"Write","tool_input":{"file_path":"'"$unplaced_path"'"}}'; then
    echo "expected allow: $unplaced_path"
    exit 1
  fi
done

echo 'ok'
