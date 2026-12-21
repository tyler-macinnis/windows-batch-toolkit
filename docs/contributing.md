# Contributing

## Guidelines

- Use lowercase dash-separated file names
- Put scripts in the correct category folder (`system`, `network`, `files`, `dev`, `git`, `fun`)
- Include the standard batch script header (Description, Usage, Requirements, Notes)
- Keep scripts focused on one purpose
- Add comments for non-obvious logic
- Avoid destructive actions unless clearly documented
- Write scripts as `.bat` files; do not add standalone `.ps1` files
- If adding external repos as submodules, place them under `submodules/`
- Run `check-submodule-updates.bat` from the repository root to check submodule updates
- If PowerShell is needed, call it from within the `.bat` file (inline
  `powershell -Command` or an embedded `<# : ... #>` hybrid section) and keep
  it Windows PowerShell 5.1 compatible

## Recommended Workflow

1. Copy `scripts/templates/script-template.bat`
2. Rename it for the new script
3. Update the header
4. Implement the logic
5. Test it on Windows to verify it works as described
6. Run `tests\run-tests.bat` to check scripts with real logic still pass
7. Add a row for the script to the matching table in `README.md`
8. Run `count-scripts.bat update` to refresh the README script total
   (`tests\run-tests.bat` fails while it is out of date)

## Style Notes

- Prefer `setlocal EnableExtensions EnableDelayedExpansion` when needed
- Use `exit /b 0` for success
- Use `exit /b 1` for failures
- Echo helpful status messages
- End scripts that prompt or print a report with `pause`, so a double-clicked window stays open
- Leave `pause` out of scripts meant for a pipeline or that only open a window
