# Windows Batch Scripts

A simple, curated collection of useful Windows batch (`.bat`) scripts, organized
into a few categories. There is no installer, launcher, menu, or build step —
just open a folder and run the script you need.

## How to Use

Run any script directly from File Explorer (double-click) or from a command
prompt:

```bat
:: Run a script
scripts\system\show-system-info.bat

:: Many scripts accept optional arguments
scripts\files\list-large-files.bat C:\Downloads 50
scripts\files\find-old-files.bat "C:\Projects" 30
```

Some scripts need an elevated prompt. If a script reports that it requires
administrator rights, right-click it and choose **Run as administrator**, or
launch it from an elevated command prompt.

Each script begins with a short header describing what it does, how to run it,
its requirements, and any important notes.

## Scripts

**80 scripts** in 6 categories (`count-scripts.bat` checks this number;
`count-scripts.bat update` refreshes it).

Scripts live under `scripts/<category>/`. Each one starts with a header
(Description, Usage, Requirements, Notes) — open the file for full details.
A starter template is at `scripts/templates/script-template.bat`.

### system

| Script | What it does |
| --- | --- |
| [`check-disk-space.bat`](scripts/system/check-disk-space.bat) | Shows disk usage information for local drives with visual indicators. |
| [`clear-temp-files.bat`](scripts/system/clear-temp-files.bat) | Clears common temporary files from the current user temp directory. |
| [`empty-recycle-bin.bat`](scripts/system/empty-recycle-bin.bat) | Empties the Recycle Bin for all drives on the current user profile. |
| [`kill-process.bat`](scripts/system/kill-process.bat) | Terminates a running process by name. |
| [`list-scheduled-tasks.bat`](scripts/system/list-scheduled-tasks.bat) | Lists all scheduled tasks with their status and next run time. |
| [`list-startup-programs.bat`](scripts/system/list-startup-programs.bat) | Lists programs configured to run at Windows startup. |
| [`open-advanced-system-properties.bat`](scripts/system/open-advanced-system-properties.bat) | Opens Advanced System Properties dialog. |
| [`open-computer-management.bat`](scripts/system/open-computer-management.bat) | Opens Windows Computer Management console. |
| [`open-control-panel.bat`](scripts/system/open-control-panel.bat) | Opens the Windows Control Panel. |
| [`open-device-manager.bat`](scripts/system/open-device-manager.bat) | Opens Windows Device Manager. |
| [`open-disk-management.bat`](scripts/system/open-disk-management.bat) | Opens Windows Disk Management. |
| [`open-event-viewer.bat`](scripts/system/open-event-viewer.bat) | Opens Windows Event Viewer. |
| [`open-god-mode.bat`](scripts/system/open-god-mode.bat) | Opens Windows God Mode - all settings in one place. |
| [`open-recycle-bin.bat`](scripts/system/open-recycle-bin.bat) | Opens the Windows Recycle Bin. |
| [`open-resource-monitor.bat`](scripts/system/open-resource-monitor.bat) | Opens Windows Resource Monitor. |
| [`open-services.bat`](scripts/system/open-services.bat) | Opens Windows Services management console. |
| [`open-task-manager.bat`](scripts/system/open-task-manager.bat) | Opens Windows Task Manager. |
| [`open-windows-settings.bat`](scripts/system/open-windows-settings.bat) | Opens Windows Settings app. |
| [`reset-icon-cache.bat`](scripts/system/reset-icon-cache.bat) | Resets the Windows icon cache to fix corrupted or missing icons. |
| [`restart-explorer.bat`](scripts/system/restart-explorer.bat) | Restarts Windows Explorer. |
| [`run-as-admin.bat`](scripts/system/run-as-admin.bat) | Relaunches this script with Administrator rights via the normal UAC prompt. |
| [`run-disk-cleanup.bat`](scripts/system/run-disk-cleanup.bat) | Launches the Windows Disk Cleanup utility. |
| [`run-dism-repair.bat`](scripts/system/run-dism-repair.bat) | Checks and repairs the Windows component store using DISM. |
| [`run-sfc-scan.bat`](scripts/system/run-sfc-scan.bat) | Runs the System File Checker to scan and repair protected system files. |
| [`set-power-plan.bat`](scripts/system/set-power-plan.bat) | Switches the active Windows power plan interactively. |
| [`show-crash-history.bat`](scripts/system/show-crash-history.bat) | Shows recent blue screens, unexpected shutdowns and app crashes. |
| [`show-event-log-errors.bat`](scripts/system/show-event-log-errors.bat) | Shows recent Error and Warning events from the System and Application logs. |
| [`show-installed-software.bat`](scripts/system/show-installed-software.bat) | Lists all installed software on the system. |
| [`show-pending-reboot.bat`](scripts/system/show-pending-reboot.bat) | Checks whether Windows is waiting for a restart, and why. |
| [`show-running-services.bat`](scripts/system/show-running-services.bat) | Lists all currently running Windows services. |
| [`show-system-info.bat`](scripts/system/show-system-info.bat) | Displays a static inventory: OS, hardware, memory, graphics, storage, network adapters. |
| [`show-system-status.bat`](scripts/system/show-system-status.bat) | Shows a live health snapshot: CPU, memory, disks, battery, network, top processes. |
| [`show-update-history.bat`](scripts/system/show-update-history.bat) | Shows recent Windows Update installs and whether each succeeded. |
| [`show-whoami-info.bat`](scripts/system/show-whoami-info.bat) | Displays detailed identity information for the current user. |
| [`update-winget-packages.bat`](scripts/system/update-winget-packages.bat) | Updates installed WinGet packages. |

### network

| Script | What it does |
| --- | --- |
| [`flush-dns.bat`](scripts/network/flush-dns.bat) | Flushes the Windows DNS resolver cache. |
| [`open-hosts-file.bat`](scripts/network/open-hosts-file.bat) | Opens the Windows hosts file in Notepad (elevated). |
| [`ping-sweep.bat`](scripts/network/ping-sweep.bat) | Pings every host in a configurable IP range to find active devices. |
| [`reset-network-stack.bat`](scripts/network/reset-network-stack.bat) | Resets key Windows network components for troubleshooting. |
| [`show-arp-table.bat`](scripts/network/show-arp-table.bat) | Displays the current ARP cache table. |
| [`show-firewall-rules.bat`](scripts/network/show-firewall-rules.bat) | Displays all enabled Windows Firewall rules grouped by direction. |
| [`show-interface-info.bat`](scripts/network/show-interface-info.bat) | Displays network interface and adapter information using netsh. |
| [`show-ip-config.bat`](scripts/network/show-ip-config.bat) | Displays full IP configuration information and exports it to a text file. |
| [`show-open-ports.bat`](scripts/network/show-open-ports.bat) | Lists all active listening ports and their owning process. |
| [`show-wifi-passwords.bat`](scripts/network/show-wifi-passwords.bat) | Displays the saved password for every Wi-Fi profile on this machine. |
| [`show-wifi-profiles.bat`](scripts/network/show-wifi-profiles.bat) | Lists all saved Wi-Fi profiles on this machine. |
| [`test-internet-connection.bat`](scripts/network/test-internet-connection.bat) | Tests connectivity to common internet endpoints. |
| [`trace-route.bat`](scripts/network/trace-route.bat) | Runs a traceroute to a target host and saves the output to a file. |

### files

| Script | What it does |
| --- | --- |
| [`backup-folder.bat`](scripts/files/backup-folder.bat) | Backs up one folder to another using robocopy. |
| [`count-files-by-type.bat`](scripts/files/count-files-by-type.bat) | Counts files grouped by extension in a target folder. |
| [`export-directory-tree.bat`](scripts/files/export-directory-tree.bat) | Exports the directory tree of a target folder to a text file. |
| [`find-old-files.bat`](scripts/files/find-old-files.bat) | Lists files not modified in the last N days. |
| [`list-large-files.bat`](scripts/files/list-large-files.bat) | Lists files larger than a specified size in MB under a target folder. |
| [`show-folder-sizes.bat`](scripts/files/show-folder-sizes.bat) | Shows the disk size of every immediate subfolder in a target directory. |

### dev

| Script | What it does |
| --- | --- |
| [`base64.bat`](scripts/dev/base64.bat) | Encodes or decodes Base64 text. |
| [`convert-epoch.bat`](scripts/dev/convert-epoch.bat) | Converts Unix timestamps to dates and dates to Unix timestamps. |
| [`convert-number.bat`](scripts/dev/convert-number.bat) | Converts numbers between binary, decimal, octal, hex with endianness options. |
| [`export-path.bat`](scripts/dev/export-path.bat) | Exports the current PATH variable to a text file, one entry per line. |
| [`generate-guid.bat`](scripts/dev/generate-guid.bat) | Generates a new GUID/UUID and copies it to clipboard. |
| [`generate-password.bat`](scripts/dev/generate-password.bat) | Generates a strong random password and copies it to clipboard. |
| [`hash-file.bat`](scripts/dev/hash-file.bat) | Calculates hash of a file (MD5, SHA1, SHA256). |
| [`kill-port.bat`](scripts/dev/kill-port.bat) | Shows what is listening on a port and offers to kill it. |
| [`show-env-vars.bat`](scripts/dev/show-env-vars.bat) | Displays all environment variables sorted alphabetically. |

### git

| Script | What it does |
| --- | --- |
| [`clean-merged-branches.bat`](scripts/git/clean-merged-branches.bat) | Deletes local branches that are already merged into the base branch. |
| [`find-large-git-files.bat`](scripts/git/find-large-git-files.bat) | Lists the largest files stored anywhere in the repository's history. |
| [`gc-all-repos.bat`](scripts/git/gc-all-repos.bat) | Runs git gc --aggressive on all Git repos under a directory. |
| [`pull-all-repos.bat`](scripts/git/pull-all-repos.bat) | Pulls updates for all Git repos under a directory, including submodules. |
| [`show-git-authors.bat`](scripts/git/show-git-authors.bat) | Shows commit counts per author for the current repository. |
| [`show-git-branches.bat`](scripts/git/show-git-branches.bat) | Lists all local and remote branches with tracking info. |
| [`show-git-log.bat`](scripts/git/show-git-log.bat) | Shows a formatted recent commit log for the current repository. |
| [`show-git-status-all.bat`](scripts/git/show-git-status-all.bat) | Shows git status for every repo with uncommitted changes under a root folder. |
| [`undo-last-commit.bat`](scripts/git/undo-last-commit.bat) | Soft-resets HEAD by one commit, keeping changes staged. |

### fun

| Script | What it does |
| --- | --- |
| [`ascii-clock.bat`](scripts/fun/ascii-clock.bat) | Shows a big ticking digital clock drawn in ASCII. |
| [`daily-briefing.bat`](scripts/fun/daily-briefing.bat) | Daily briefing script with system info, weather, and fun facts. |
| [`fake-hack.bat`](scripts/fun/fake-hack.bat) | Simulates a dramatic hacking sequence in the terminal. |
| [`magic-8-ball.bat`](scripts/fun/magic-8-ball.bat) | Ask the Magic 8-Ball a yes/no question. |
| [`matrix-rain.bat`](scripts/fun/matrix-rain.bat) | Displays a slow, full-window Matrix-style number rain. |
| [`rick-roll.bat`](scripts/fun/rick-roll.bat) | Opens a very important and urgent message in your browser. |
| [`text-to-speech.bat`](scripts/fun/text-to-speech.bat) | Speaks any text you type using Windows text-to-speech. |
| [`wargames.bat`](scripts/fun/wargames.bat) | Simulates the WOPR terminal sequence from the movie WarGames (1983). |

## Submodules

Use `submodules/` at the repository root for external script collections you
want to include as Git submodules.

Example:

```bat
git submodule add https://github.com/<owner>/<repo>.git submodules/<repo-name>
git submodule update --init --recursive
```

To check whether configured submodules in `.gitmodules` have remote updates
available, run:

```bat
check-submodule-updates.bat
```

You can also filter to a specific folder path (relative to repo root):

```bat
check-submodule-updates.bat third-party
```

Everything in this toolkit is a `.bat` file. When a script needs PowerShell,
the PowerShell code is embedded in (or invoked inline from) the `.bat` file
itself — there are no standalone `.ps1` files — and it targets Windows
PowerShell 5.1 for maximum compatibility.

## Docs

- [Contributing](docs/contributing.md)
- [Naming conventions](docs/naming-conventions.md)
- [Script template](docs/script-template.md)

## Reference Repositories

- [windows11-scripts](https://github.com/shoober420/windows11-scripts/tree/main)

## License

[MIT](LICENSE)
