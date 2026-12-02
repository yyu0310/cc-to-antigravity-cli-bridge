# Claude Code to Antigravity CLI (agy) bridge

[繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md)

> **CC** = Claude Code, **agy** = Antigravity CLI throughout.

Drive Google's Antigravity CLI (`agy`) from Claude Code: use your Gemini subscription for search and model work that pairs well with Claude, share one system prompt, and optionally lift headless answers with a research-method prefix.

Replaces [claude-code-antigravity-ide-bridge](https://github.com/yyu0310/claude-code-antigravity-ide-bridge), which is now archived. Third in the CC harness bridge series (Grok, Codex, Antigravity).

## Why this is useful

Claude Code stays the daily driver; `agy` is the complementary lane.

### 1. Search that survives anti-bot

Claude's `web_search` / `web_fetch` often fail on pages with light anti-bot protection. Gemini Pro through `agy` frequently still reaches those sources. Run both and compare: when Claude comes back empty, Gemini may still return usable material. That dual-track check is the main day-to-day value.

### 2. Use the Gemini quota you already pay for (or got free)

Many people still have an active Gemini student year from the 2025 promo, or another Google subscription with Pro / Flash access. After switching daily work to Claude, that quota often sits unused. `agy -p` turns it into one-shot research and assist calls without leaving the terminal.

Old Gemini CLI was deprecated on 2026-06-18; subscription access today goes through Antigravity CLI (`agy`).

### 3. A second opinion next to Claude

Google removed Claude and GPT-OSS from `agy` on 2026-11-02, so it is Gemini-only now. That still works as a second opinion: parallel drafts, cross-checks on a Claude answer, or overflow when you want another pass without burning your main CC session the same way. See [Models](#models) for what the list looks like today.

### 4. Better headless answers with a research prefix

Bare `agy -p` (or `grok -p` / `claude -p`) tends to give vague sources and mixed fact/opinion. [`research-prefix.md`](research-prefix.md) is a short, model-agnostic prefix that asks for multi-angle search, dated sources, and a decision-first answer. `scripts/ccagy.sh` applies it for you.

## Install

```bash
# macOS (Homebrew)
brew install --cask antigravity-cli

# macOS / Linux (official script)
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

Run `agy` once, choose "Login with Google", and sign in with the account that holds your Gemini subscription. Do not set `GEMINI_API_KEY`: if it is present, the CLI bills through the API instead of your subscription.

## Quick start

```bash
# research with prefix, clean cwd (recommended)
scripts/ccagy.sh "best fried chicken in Taipei"
scripts/ccagy.sh "your question" "<display name from agy models>"

# raw one-shot
agy -p "your question" --model "<display name from agy models>"

# check the model picker against fixed fake lists (no agy call)
scripts/ccagy.sh --selftest
```

`ccagy.sh` prepends the research prefix and runs from a temp directory so project `AGENTS.md` / rules do not leak into a pure research query. With no model argument it reads `agy models` and picks a Pro family first, then the newest version, then High effort. Any `Gemini <version> <Family> (<effort>)` line counts, so a rename or a new family name does not break it. It exits 1 with "no Gemini model found" only when the list has no Gemini model.

Measured effect (same Gemini 3.1 Pro, same query): without the prefix, a flat list with vague sources and no dates; with it, a decision-first answer, named sources with dates, facts separated from opinion, and which search angles were used.

## Share your system prompt

`agy` reads `AGENTS.md` from the working directory. Symlink it to your existing `CLAUDE.md` so both tools share one file:

```bash
ln -s CLAUDE.md AGENTS.md
```

## Models

`--model` takes the exact display name from `agy models`. The list changes often, so treat `agy models` as the source of truth and do not copy names from a table. In a 2026-12 test it listed only Gemini 4 Hydrogen (High, XHigh, Medium, Low), with no Pro or Flash in the name. `ccagy.sh` picks from the live list for you. It reads `agy models` on every run, so when Google renames or removes a model you don't need to change anything. Pass a model name only when you want a specific one.

Google removed Claude and GPT-OSS from `agy` on 2026-11-02.

Which models you see depends on your Google plan. Gemini 4 Hydrogen is on every plan and is the default for Free, Google AI Plus and trial accounts; paid Google AI Pro and Ultra plans add more. Google changes this list too, so check the [models page](https://antigravity.google/docs/models). If `agy` answers `unavailable` for a model, that is plan gating, not a broken wrapper.

## Scope notes

This is a thin bridge on purpose. As of 2026-07, `agy` has no native memory API and no documented hook schema, so you will not get Grok-bridge-style memory sync or hook adapters here. Soft rules live in `AGENTS.md`; per-conversation state under `~/.gemini/antigravity-cli/brain/` is not a shared knowledge base.

If you want a full Claude environment replacement, use Claude Code. If you want stronger search, better use of a Gemini subscription, and an easy second model path, this repo is for that.

## Files

- `research-prefix.md`: research-method prompt prefix (English)
- `scripts/ccagy.sh`: prefix + `agy -p` from a clean cwd, with a `--selftest` for the model picker
- `README.md` (EN, default) / `README.zh-TW.md` / `README.zh-CN.md`
- `AGENTS.md`: shared system prompt; `CLAUDE.md` is a symlink to it
