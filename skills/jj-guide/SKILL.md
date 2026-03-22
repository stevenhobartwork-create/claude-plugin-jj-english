---

<!-- SPDX-License-Identifier: MIT -->
<!-- Original skill structure: kawaz/claude-plugin-jj (c) 2025 Yoshiaki Kawazu -->
<!-- Content incorporated from: danverbraganza/jujutsu-skill (c) 2026 jujutsu-skill contributors -->
<!-- English rewrite and jj manual references: (c) 2026 Steven McNeil -->
description: "jj (Jujutsu VCS) daily operations guide. Activate FIRST on any VCS operation. If .jj/ exists, this is a jj repo — git commands will be blocked."
---

<!-- SPDX-License-Identifier: MIT -->
<!-- Original skill structure: kawaz/claude-plugin-jj (c) 2025 Yoshiaki Kawazu -->
<!-- Content incorporated from: danverbraganza/jujutsu-skill (c) 2026 jujutsu-skill contributors -->
<!-- English rewrite and jj manual references: (c) 2026 Steven McNeil -->

# jj Guide — Git→jj for Claude Code Agents

**Manual:** https://jj-vcs.dev/docs/
**Tutorial:** https://jj-vcs.dev/docs/tutorial/
**CLI reference:** https://jj-vcs.dev/docs/cli-reference/

## Core Concept

jj has NO staging area. All working copy changes auto-snapshot into the `@` commit.
- Edit files → changes appear in `@` automatically
- `jj new` creates a fresh empty commit on top of `@`
- `jj describe -m "msg"` sets the message on `@`
- There is no `git add` equivalent — it's not needed

## Git → jj Translation

| Git | jj | Notes |
|---|---|---|
| `git status` | `jj status` / `jj st` | |
| `git log` | `jj log` | Uses revsets, not branch refs |
| `git diff` | `jj diff` | Shows working copy changes |
| `git diff --staged` | N/A | No staging area |
| `git add . && git commit -m "msg"` | `jj describe -m "msg" && jj new` | Or: `jj commit -m "msg"` |
| `git commit --amend` | `jj describe -m "new msg"` | Message only |
| `git commit --amend` (content) | Just edit files — `@` auto-updates | |
| `git branch <name>` | `jj bookmark create <name>` | Bookmarks ≈ branches |
| `git checkout <branch>` | `jj edit <change-id>` | |
| `git push` | `jj git push` | Pushes bookmarked changes |
| `git pull` | `jj git fetch && jj rebase -d main@origin` | Two-step |
| `git stash` | Not needed | Just `jj new`, old work stays in parent |
| `git merge` | `jj new branch1 branch2` | Creates merge commit |
| `git rebase -i` | `jj rebase -r <rev> -d <dest>` | Non-interactive, no editor |
| `git gc` | `jj util gc` | Garbage collection |
| `git log --graph` | `jj log` | Graph is default |

## Common Workflows

```bash
# Start new work
jj new -m "feat: add widget"
# ... edit files ...
jj status                    # See what changed
jj diff                      # See the diff

# Commit and move on
jj describe -m "feat: add widget with tests"
jj new                       # Start fresh change

# Amend the previous commit
jj edit @-                   # Go back to parent
# ... fix something ...
jj new                       # Return to tip

# Push to remote
jj bookmark set main         # Point 'main' at current change
jj git push                  # Push to remote
```

## Revsets (jj's query language)

| Revset | Meaning |
|---|---|
| `@` | Working copy (current change) |
| `@-` | Parent of working copy |
| `@--` | Grandparent |
| `trunk()` | Main branch tip |
| `mine()` | Your commits |
| `description("keyword")` | Commits matching description |
| `file("path")` | Commits touching a file |
| `ancestors(@, 5)` | Last 5 ancestors |

**Reference:** https://jj-vcs.dev/docs/revsets/

## Claude Code Specifics

IMPORTANT: NEVER use interactive jj commands (`jj split` without `-r`, `jj squash -i`) — they open an editor and hang the agent.

IMPORTANT: `.git/index.lock` may appear from Claude Code's background monitoring. Fix: `mv .git/index.lock /tmp/` before any jj operation.

IMPORTANT: The `/commit` slash command uses hardcoded git. Avoid it — use `jj describe` + `jj new` manually.

The jj-guard hook automatically blocks `git *` commands and suggests the jj equivalent. For git-only operations (submodule, lfs): prefix with `:;git`.

## References

- **jj Manual:** https://jj-vcs.dev/docs/
- **Config reference:** https://jj-vcs.dev/docs/config/
- **Revsets:** https://jj-vcs.dev/docs/revsets/
- **Filesets:** https://jj-vcs.dev/docs/filesets/
- **Templates:** https://jj-vcs.dev/docs/templates/
- **GitHub integration:** https://jj-vcs.dev/docs/github/
- **Upstream plugin:** https://github.com/kawaz/claude-plugin-jj
- **jj-vcs skill:** https://github.com/danverbraganza/jujutsu-skill
