#!/bin/bash
# SPDX-License-Identifier: MIT
# Original: kawaz/claude-plugin-jj (c) 2025 Yoshiaki Kawazu
# English translation: (c) 2026 Steven McNeil
# PreToolUse hook: block git commands in jj-managed repos
set -euo pipefail

suggest_deny() {
    local reason="$1"
    jq -cn --arg reason "$reason" '{
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": $reason
        }
    }'
    exit 1
}

input=$(</dev/stdin)
command=$(jq -r '.tool_input.command // empty' <<< "$input")

[[ -z "$command" ]] && exit 0
[[ ! -d ".jj" ]] && exit 0
[[ "$command" != git\ * ]] && exit 0

suggest_deny "BLOCKED: This is a jj-managed repo. Use jj instead of git.

Equivalents:
  git status  → jj status
  git log     → jj log
  git diff    → jj diff
  git add+commit → jj new -m \"msg\" (changes auto-snapshot)
  git commit --amend → jj describe -m \"msg\"
  git gc      → jj util gc

For git-only ops (submodule, lfs): prefix with :;git
See jj:jj-guide skill for full reference."
