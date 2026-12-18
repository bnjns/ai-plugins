#!/usr/bin/env bash
# Per-plugin gate definitions. Sourced by lib.sh.

GATED_SKILLS=(
  writing-conventions
)

# tr, not ${1,,}: bash 3.2 (macOS /bin/bash) has no case conversion.
lowercase() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

# Directory exemptions need a path placed inside the project. An absolute path
# here means the guard couldn't place it, and ".." can climb out of an exempt dir.
is_unplaced_path() {
  [[ "$1" == /* || "$1" =~ (^|/)\.\.(/|$) ]]
}

# Agent instructions, skills, commands and agent definitions are written for
# agents, not people.
is_agent_instruction_path() {
  local rel="$1"
  [[ "$(lowercase "$rel")" =~ (^|/)(agents|claude|skill)\.md$ ]] && return 0
  is_unplaced_path "$rel" && return 1
  [[ "$rel" =~ (^|/)(skills|\.agents|\.cursor)/ ]] && return 0
  [[ "$rel" =~ (^|/)plugins/[^/]+/(agents|commands)/ ]] && return 0
  is_claude_wiring_path "$rel"
}

is_non_prose_path() {
  local rel="$1"
  [[ "$(lowercase "$rel")" =~ (^|/)(requirements[^/]*|constraints[^/]*|cmakelists|robots)\.txt$ ]] && return 0
  is_unplaced_path "$rel" && return 1
  [[ "$(lowercase "$rel")" =~ (^|/)requirements/[^/]+\.txt$ ]] && return 0
  [[ "$rel" =~ (^|/)(fixtures|__fixtures__|testdata|__snapshots__)/ ]]
}

is_prose_path() {
  [[ "$(lowercase "$1")" =~ \.(md|mdx|markdown|rst|adoc|txt)$ ]] || return 1
  is_agent_instruction_path "$1" && return 1
  ! is_non_prose_path "$1"
}
