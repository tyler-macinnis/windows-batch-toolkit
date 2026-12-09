# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A flat collection of standalone Windows `.bat` scripts under `scripts/<category>/`
(`system`, `network`, `files`, `dev`, `git`, `fun`, plus `templates`). There is
no build step, launcher, menu, or shared library — each script is run directly
and must work on its own. Keep it that way: don't add a launcher or
cross-script dependencies.

## Commands

```bat
:: Run the test suite (smoke tests for scripts with real logic)
tests\run-tests.bat

:: Run any script directly
scripts\dev\convert-number.bat hex FF

:: Check git submodules for remote updates (does not move pinned commits)
check-submodule-updates.bat
```

`tests\run-tests.bat` has no per-test selector; each case is one
`call :check "<args>" "<expected substring>"` line that runs the script and
`findstr`s its output (`:check` is for `convert-number.bat`; `call :smoke
"<script in scripts\system>" "<expected substring>"` covers other scripts). To
add a test, add a `:check` or `:smoke` line; to run one case, run
the script with those args by hand. The expected string must only appear in
correct output, not in the echoed input.

## Conventions that matter

- **Everything is `.bat`.** No standalone `.ps1` files. When PowerShell is
  needed, either inline `powershell -NoProfile -Command "..."` or use the
  polyglot hybrid where line 1 is `<# : batch portion` and the batch half runs
  the file's own PowerShell half (see `scripts/dev/convert-number.bat`).
  Target Windows PowerShell 5.1.
- **Pass user input to PowerShell via environment variables** (`$env:INPUT`),
  never by interpolating it into the `-Command` string — that was an injection
  bug fixed in `base64.bat`.
- **Header block is required** on every script (Description, Usage,
  Requirements, Notes) — copy `scripts/templates/script-template.bat`. The
  README's per-script tables are built from the `Description` lines, so keep
  them one short sentence.
- **Admin scripts** detect elevation with `net session >nul 2>&1` and say
  "Run as Administrator" in the header; `run-as-admin.bat` shows the honest UAC
  self-elevation pattern (no UAC bypasses).
- `exit /b 0` on success, `exit /b 1` on failure; `pause` only in interactive
  scripts.
- Avoid `wmic` (deprecated/removed on current Windows) — use PowerShell CIM
  instead.
- Watch `set /a` 32-bit overflow for file sizes (≥2 GB); do size math in
  PowerShell.
- Scripts that write reports next to themselves must have the output name
  added to `.gitignore` (they can contain MACs, host names, user paths).
- Names are lowercase, dash-separated, action-first (`show-ip-config.bat`).

## When adding, removing, or renaming a script

Update the matching table under `## Scripts` in `README.md` (one row per
script, linking to the file, using its header Description).

## Submodules

External script collections go under `submodules/` as git submodules
(currently `submodules/git-manager`). Don't edit their contents here.
