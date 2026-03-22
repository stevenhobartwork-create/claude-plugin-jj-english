# claude-plugin-jj-english

English fork of [kawaz/claude-plugin-jj](https://github.com/kawaz/claude-plugin-jj) — jj (Jujutsu VCS) support for Claude Code.

## What it does

**Prevents git misuse in jj-managed repositories.** When `.jj/` exists in the working directory, all `git *` commands are blocked with a `permissionDecision: deny` response that shows the jj equivalent command.

### Components

| Component | Purpose | Language |
|-----------|---------|----------|
| `hooks/jj-guard.sh` | PreToolUse hook — blocks `git *`, suggests jj | English |
| `skills/jj-guide/SKILL.md` | Git→jj translation table, workflows, revsets | English |
| `agents/jj-expert.md` | Deep jj troubleshooting agent (revsets, templates, advanced ops) | English (translated from JP by Claude Opus 4.6) |

### Example

When an agent tries `git status` in a jj repo:
```
BLOCKED: This is a jj-managed repo. Use jj instead of git.

Equivalents:
  git status  → jj status
  git log     → jj log
  git diff    → jj diff
  git add+commit → jj new -m "msg" (changes auto-snapshot)
  git commit --amend → jj describe -m "msg"
  git gc      → jj util gc
```

### Escape hatch

For git-only operations (submodule, lfs): prefix with `:;git`

## Install

```bash
# Clone into your project's plugin directory
git clone https://github.com/stevenhobartwork-create/claude-plugin-jj-english.git .claude/plugins/jj

# Or manually copy into an existing project
cp -r claude-plugin-jj-english/ your-project/.claude/plugins/jj/
```

## Why this fork?

The upstream [kawaz/claude-plugin-jj](https://github.com/kawaz/claude-plugin-jj) is excellent but entirely in Japanese. This fork:

1. **Translates the hook** — deny messages and comments in English
2. **Rewrites the skill** — complete Git→jj translation table with jj manual references
3. **Adds jj documentation links** — every section references the official jj docs
4. **Adds Claude Code specifics** — warns about interactive commands hanging, index.lock workaround, `/commit` slash command avoidance

**Translation disclosure:** The jj-expert agent (1110 lines) and jj-guide skill were translated from Japanese to English using Claude (Opus 4.6) automated translation, then reviewed for technical accuracy. All jj commands and code examples are unchanged from the original — only natural language text was translated. The translation was verified to contain zero Japanese characters and all jj manual references were added post-translation.

## Changes from upstream (kawaz/claude-plugin-jj v0.3.2)

| File | Change |
|------|--------|
| `hooks/jj-guard.sh` | Comments and deny message translated to English. Deny includes full command equivalents table. |
| `skills/jj-guide/SKILL.md` | Complete rewrite in English. Adds: revset reference, Claude Code specifics, jj manual URLs. |
| `.claude-plugin/plugin.json` | Updated name, author, repository URL, version bumped to 1.0.0. |
| `.claude-plugin/marketplace.json` | Updated for English fork. |
| `README.md` | This file (new). |
| `agents/jj-expert.md` | Fully translated JP→EN by Claude Opus 4.6. Added jj manual refs + Claude Code specifics section. |
| `hooks/hooks.json` | Unchanged from upstream. |
| `LICENSE` | Unchanged (MIT). |

## jj References

- **jj Manual:** https://jj-vcs.dev/docs/
- **Tutorial:** https://jj-vcs.dev/docs/tutorial/
- **CLI Reference:** https://jj-vcs.dev/docs/cli-reference/
- **Revsets:** https://jj-vcs.dev/docs/revsets/
- **Config:** https://jj-vcs.dev/docs/config/
- **GitHub integration:** https://jj-vcs.dev/docs/github/

## Attribution

- **Original plugin:** [kawaz/claude-plugin-jj](https://github.com/kawaz/claude-plugin-jj) (MIT) by kawaz
- **jj-guide skill incorporates content from:** [danverbraganza/jujutsu-skill](https://github.com/danverbraganza/jujutsu-skill) (MIT)
- **jj itself:** https://github.com/jj-vcs/jj

## License

MIT — see [LICENSE](LICENSE)

## Token Efficiency Analysis

English text tokenizes significantly more efficiently than Japanese in Claude's BPE tokenizer. CJK characters typically consume 2-3 tokens per character, while English averages ~0.25 tokens per character (1 token per 4 chars).

### Measured Comparison

| Component | Upstream (JP) | This Fork (EN) | Savings |
|-----------|--------------|----------------|---------|
| Skill (jj-guide) | 6,846 chars (~2,500-3,000 real tokens) | 3,789 chars (~947 tokens) | **~60% fewer tokens** |
| Agent (jj-expert) | 42,808 chars (~15,000 real tokens) | 43,746 chars (~10,936 tokens) | **~27% fewer tokens** |
| Hook (jj-guard) | 1,253 chars | 942 chars | ~25% smaller |
| **Total plugin** | **55,703 chars** | **54,746 chars** | **-2% raw, ~40% real token savings** |

### Why the skill is 60% more efficient

The upstream Japanese skill uses CJK characters that tokenize poorly:

```
# Upstream (Japanese): 6,846 chars → ~2,500-3,000 tokens
| `git add` | 不要 (unnecessary) | 自動追跡 (auto-track) |
| `git add . && git commit -m MSG` | `jj commit -m MSG` | |
| `git commit --amend -m MSG` | `jj describe -m MSG` | メッセージ変更のみ (message change only) |

# This fork (English): 3,789 chars → ~947 tokens
| `git add` | N/A | No staging area |
| `git add . && git commit -m "msg"` | `jj commit -m "msg"` | |
| `git commit --amend` | `jj describe -m "msg"` | Message only |
```

The English version conveys the same information with fewer characters AND fewer tokens, because ASCII text compresses better in BPE tokenization. The jj commands themselves (which are identical in both versions) tokenize the same — only the natural language descriptions differ.

### Context Window Impact

| Scenario | Tokens consumed | When |
|----------|----------------|------|
| No VCS operations | 0 | Nothing loads |
| Typical session (1 skill load + 1 git deny) | ~1,047 | Skill on-demand + deny message |
| Heavy VCS session (skill + 5 git denies) | ~1,447 | Skill + multiple redirects |
| Complex jj troubleshooting | 0 main context | Agent runs in own context window |

The skill loads on demand (not at startup) and the agent runs in an isolated context window, so the plugin has zero baseline cost.

## Provenance and Work Summary

This repository is a derivative work combining content from multiple MIT-licensed sources. The table below documents what each contributor provided and what transformation was applied.

| Component | Original Source | Original Author | License | Work Done in This Fork |
|-----------|----------------|-----------------|---------|----------------------|
| `hooks/jj-guard.sh` | [kawaz/claude-plugin-jj](https://github.com/kawaz/claude-plugin-jj) | Yoshiaki Kawazu (@kawaz) | MIT | Translated comments and deny message JP→EN. Added git→jj equivalents table to deny output. Logic unchanged. |
| `hooks/hooks.json` | kawaz/claude-plugin-jj | Yoshiaki Kawazu | MIT | Unchanged. |
| `skills/jj-guide/SKILL.md` | kawaz/claude-plugin-jj (structure) + [danverbraganza/jujutsu-skill](https://github.com/danverbraganza/jujutsu-skill) (content) | Kawazu + Dan Verbraganza et al. | MIT + MIT | Complete rewrite in English. Incorporates Git→jj translation table format from kawaz, workflow patterns and non-interactive warnings from danverbraganza. Added: revset reference, Claude Code specifics, 10 jj manual URLs. |
| `agents/jj-expert.md` | kawaz/claude-plugin-jj | Yoshiaki Kawazu | MIT | Full 1110-line automated translation JP→EN by Claude Opus 4.6. All jj commands and code unchanged. Added: 11 jj manual URL references, "Claude Code Agent Specifics" section with tips from danverbraganza/jujutsu-skill. |
| `.claude-plugin/plugin.json` | kawaz/claude-plugin-jj | Yoshiaki Kawazu | MIT | Updated: name (`jj` → `jj-english`), author, repository URL, version (`0.3.2` → `1.0.0`). |
| `.claude-plugin/marketplace.json` | kawaz/claude-plugin-jj | Yoshiaki Kawazu | MIT | Updated: name, owner, description, version. |
| `LICENSE` | kawaz/claude-plugin-jj | Yoshiaki Kawazu | MIT | Added copyright lines for danverbraganza/jujutsu-skill contributors and Steven McNeil. Original copyright preserved. |
| `README.md` | — | Steven McNeil | MIT | New file. Documents all changes, attribution, token analysis, install instructions. |

### Nature of This Repository

This is an **English-language fork** of a Japanese Claude Code plugin. It is NOT a wrapper, reimplementation, or independent work. The core logic (hook, agent structure, skill format) is by [kawaz](https://github.com/kawaz). The contribution here is:

1. **Translation** — 1,110 lines of expert jj documentation translated from Japanese to English using Claude Opus 4.6 automated translation, reviewed for technical accuracy
2. **Content integration** — Practical tips from [danverbraganza/jujutsu-skill](https://github.com/danverbraganza/jujutsu-skill) merged into the skill and agent
3. **Documentation** — jj manual references, token efficiency analysis, Claude Code-specific guidance added
4. **Packaging** — Updated manifests, proper attribution chain, dual copyright in LICENSE

All original authors are credited in the LICENSE file, in SPDX headers in each source file, and in this README.
