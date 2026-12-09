# Windows Batch Toolkit

**Small, single-file Windows scripts. No installs. Just double-click.**

![Platform: Windows](https://img.shields.io/badge/platform-Windows-0078D6?logo=windows&logoColor=white)
![Language: Batch](https://img.shields.io/badge/language-Batch-4D4D4D?logo=windowsterminal&logoColor=white)
![PowerShell 5.1](https://img.shields.io/badge/PowerShell-5.1-5391FE?logo=powershell&logoColor=white)
![License: MIT](https://img.shields.io/badge/license-MIT-green)

```bat
@echo off
title windows-batch-toolkit
echo Hello again, old friend.
pause
```

## Why batch files?

The first program I ever wrote was a `.bat` file, and something about them
still holds a special place in my heart.

There's no compiler, no runtime and nothing to install: a plain text file, a
double-click, and Windows does exactly what you wrote. This repo is where I
keep the batch scripts worth keeping, small tools that still earn their place
on a modern Windows machine.

## Quick start

```bat
git clone --recurse-submodules https://github.com/tyler-macinnis/windows-batch-toolkit.git
cd windows-batch-toolkit

:: Run any script directly, or double-click it in File Explorer
scripts\system\show-system-status.bat

:: Many scripts take optional arguments
scripts\dev\convert-epoch.bat 1700000000
scripts\files\list-large-files.bat C:\Downloads 50
```

Scripts that need administrator rights say so in their header. Right-click
them and choose **Run as administrator**, or run them from an elevated prompt.

## Scripts

**100 scripts** in 6 categories.

Every script opens with a short header (Description, Usage, Requirements,
Notes), so the file itself is the documentation.

### 🖥️ system

Peek at, tune and repair Windows.

| Script | What it does |
| --- | --- |
| [`check-disk-space.bat`](scripts/system/check-disk-space.bat) | Shows disk usage information for local drives with visual indicators. |
| [`clear-temp-files.bat`](scripts/system/clear-temp-files.bat) | Clears common temporary files from the current user temp directory. |
| [`create-restore-point.bat`](scripts/system/create-restore-point.bat) | Creates a System Restore point with a name you choose. |
| [`empty-recycle-bin.bat`](scripts/system/empty-recycle-bin.bat) | Empties the Recycle Bin for all drives on the current user profile. |
| [`export-drivers.bat`](scripts/system/export-drivers.bat) | Backs up all third-party drivers to a folder so you can reinstall them later. |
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
| [`schedule-shutdown.bat`](scripts/system/schedule-shutdown.bat) | Shuts down or restarts the PC after a number of minutes, or cancels it. |
| [`set-power-plan.bat`](scripts/system/set-power-plan.bat) | Switches the active Windows power plan interactively. |
| [`show-battery-report.bat`](scripts/system/show-battery-report.bat) | Shows battery health and opens the full Windows battery report. |
| [`show-boot-history.bat`](scripts/system/show-boot-history.bat) | Shows recent boots, how each previous session ended, and how long boots took. |
| [`show-crash-history.bat`](scripts/system/show-crash-history.bat) | Shows recent blue screens, unexpected shutdowns and app crashes. |
| [`show-defender-status.bat`](scripts/system/show-defender-status.bat) | Shows whether Microsoft Defender is protecting this PC and how fresh its definitions are. |
| [`show-display-info.bat`](scripts/system/show-display-info.bat) | Shows each monitor's name, resolution, refresh rate and scaling. |
| [`show-event-log-errors.bat`](scripts/system/show-event-log-errors.bat) | Shows recent Error and Warning events from the System and Application logs. |
| [`show-installed-software.bat`](scripts/system/show-installed-software.bat) | Lists all installed software on the system. |
| [`show-pending-reboot.bat`](scripts/system/show-pending-reboot.bat) | Checks whether Windows is waiting for a restart, and why. |
| [`show-running-services.bat`](scripts/system/show-running-services.bat) | Lists all currently running Windows services. |
| [`show-system-info.bat`](scripts/system/show-system-info.bat) | Displays a static inventory: OS, hardware, memory, graphics, storage, network adapters. |
| [`show-system-status.bat`](scripts/system/show-system-status.bat) | Shows a live health snapshot: CPU, memory, disks, battery, network, top processes. |
| [`show-update-history.bat`](scripts/system/show-update-history.bat) | Shows recent Windows Update installs and whether each succeeded. |
| [`show-usb-devices.bat`](scripts/system/show-usb-devices.bat) | Lists the USB devices plugged in right now, with their real product names. |
| [`show-whoami-info.bat`](scripts/system/show-whoami-info.bat) | Displays detailed identity information for the current user. |
| [`toggle-dark-mode.bat`](scripts/system/toggle-dark-mode.bat) | Switches Windows and apps between light and dark mode. |
| [`update-winget-packages.bat`](scripts/system/update-winget-packages.bat) | Updates installed WinGet packages. |

### 🌐 network

Diagnose connections, ports, DNS and Wi-Fi.

| Script | What it does |
| --- | --- |
| [`check-ssl-cert.bat`](scripts/network/check-ssl-cert.bat) | Shows a website's TLS certificate: who issued it, when it expires, and whether it is trusted. |
| [`flush-dns.bat`](scripts/network/flush-dns.bat) | Flushes the Windows DNS resolver cache. |
| [`open-hosts-file.bat`](scripts/network/open-hosts-file.bat) | Opens the Windows hosts file in Notepad (elevated). |
| [`ping-sweep.bat`](scripts/network/ping-sweep.bat) | Pings every host in a configurable IP range to find active devices. |
| [`reset-network-stack.bat`](scripts/network/reset-network-stack.bat) | Resets key Windows network components for troubleshooting. |
| [`show-arp-table.bat`](scripts/network/show-arp-table.bat) | Displays the current ARP cache table. |
| [`show-firewall-rules.bat`](scripts/network/show-firewall-rules.bat) | Displays all enabled Windows Firewall rules grouped by direction. |
| [`show-interface-info.bat`](scripts/network/show-interface-info.bat) | Displays network interface and adapter information using netsh. |
| [`show-ip-config.bat`](scripts/network/show-ip-config.bat) | Displays full IP configuration information and exports it to a text file. |
| [`show-open-ports.bat`](scripts/network/show-open-ports.bat) | Lists all active listening ports and their owning process. |
| [`show-public-ip.bat`](scripts/network/show-public-ip.bat) | Shows your public (internet-facing) IPv4 and IPv6 addresses. |
| [`show-wifi-passwords.bat`](scripts/network/show-wifi-passwords.bat) | Displays the saved password for every Wi-Fi profile on this machine. |
| [`show-wifi-profiles.bat`](scripts/network/show-wifi-profiles.bat) | Lists all saved Wi-Fi profiles on this machine. |
| [`test-internet-connection.bat`](scripts/network/test-internet-connection.bat) | Tests connectivity to common internet endpoints. |
| [`trace-route.bat`](scripts/network/trace-route.bat) | Runs a traceroute to a target host and saves the output to a file. |

### 📁 files

Find, measure, back up and tidy files.

| Script | What it does |
| --- | --- |
| [`backup-folder.bat`](scripts/files/backup-folder.bat) | Backs up one folder to another using robocopy. |
| [`count-files-by-type.bat`](scripts/files/count-files-by-type.bat) | Counts files grouped by extension in a target folder. |
| [`export-directory-tree.bat`](scripts/files/export-directory-tree.bat) | Exports the directory tree of a target folder to a text file. |
| [`find-duplicate-files.bat`](scripts/files/find-duplicate-files.bat) | Finds files with identical contents under a folder. |
| [`find-empty-folders.bat`](scripts/files/find-empty-folders.bat) | Lists folders that contain no files, and can delete them. |
| [`find-old-files.bat`](scripts/files/find-old-files.bat) | Lists files not modified in the last N days. |
| [`list-large-files.bat`](scripts/files/list-large-files.bat) | Lists files larger than a specified size in MB under a target folder. |
| [`show-folder-sizes.bat`](scripts/files/show-folder-sizes.bat) | Shows the disk size of every immediate subfolder in a target directory. |

### 🛠️ dev

Little helpers for everyday coding.

| Script | What it does |
| --- | --- |
| [`base64.bat`](scripts/dev/base64.bat) | Encodes or decodes Base64 text. |
| [`convert-epoch.bat`](scripts/dev/convert-epoch.bat) | Converts Unix timestamps to dates and dates to Unix timestamps. |
| [`convert-number.bat`](scripts/dev/convert-number.bat) | Converts numbers between binary, decimal, octal, hex with endianness options. |
| [`export-path.bat`](scripts/dev/export-path.bat) | Exports the current PATH variable to a text file, one entry per line. |
| [`format-json.bat`](scripts/dev/format-json.bat) | Checks that JSON is valid and pretty-prints it with 2-space indents. |
| [`generate-guid.bat`](scripts/dev/generate-guid.bat) | Generates a new GUID/UUID and copies it to clipboard. |
| [`generate-password.bat`](scripts/dev/generate-password.bat) | Generates a strong random password and copies it to clipboard. |
| [`hash-file.bat`](scripts/dev/hash-file.bat) | Calculates hash of a file (MD5, SHA1, SHA256). |
| [`kill-port.bat`](scripts/dev/kill-port.bat) | Shows what is listening on a port and offers to kill it. |
| [`show-env-vars.bat`](scripts/dev/show-env-vars.bat) | Displays all environment variables sorted alphabetically. |
| [`time-command.bat`](scripts/dev/time-command.bat) | Runs a command and reports how long it took. |
| [`url-encode.bat`](scripts/dev/url-encode.bat) | URL-encodes or decodes text. |

### 🌿 git

Work in one repo or a whole folder of them.

| Script | What it does |
| --- | --- |
| [`clean-merged-branches.bat`](scripts/git/clean-merged-branches.bat) | Deletes local branches that are already merged into the base branch. |
| [`find-large-git-files.bat`](scripts/git/find-large-git-files.bat) | Lists the largest files stored anywhere in the repository's history. |
| [`gc-all-repos.bat`](scripts/git/gc-all-repos.bat) | Runs git gc --aggressive on all Git repos under a directory. |
| [`pull-all-repos.bat`](scripts/git/pull-all-repos.bat) | Pulls updates for all Git repos under a directory, including submodules. |
| [`show-git-authors.bat`](scripts/git/show-git-authors.bat) | Shows commit counts per author for the current repository. |
| [`show-git-branches.bat`](scripts/git/show-git-branches.bat) | Lists all local and remote branches with tracking info. |
| [`show-git-churn.bat`](scripts/git/show-git-churn.bat) | Lists the files changed most often in the current repository. |
| [`show-git-log.bat`](scripts/git/show-git-log.bat) | Shows a formatted recent commit log for the current repository. |
| [`show-git-status-all.bat`](scripts/git/show-git-status-all.bat) | Shows git status for every repo with uncommitted changes under a root folder. |
| [`undo-last-commit.bat`](scripts/git/undo-last-commit.bat) | Soft-resets HEAD by one commit, keeping changes staged. |

### 🎉 fun

Because a terminal should be fun sometimes.

| Script | What it does |
| --- | --- |
| [`ascii-clock.bat`](scripts/fun/ascii-clock.bat) | Shows a big ticking digital clock drawn in ASCII. |
| [`countdown-timer.bat`](scripts/fun/countdown-timer.bat) | Counts down in big ASCII digits, then beeps. |
| [`daily-briefing.bat`](scripts/fun/daily-briefing.bat) | Daily briefing script with system info, weather, and fun facts. |
| [`fake-hack.bat`](scripts/fun/fake-hack.bat) | Simulates a dramatic hacking sequence in the terminal. |
| [`guess-the-number.bat`](scripts/fun/guess-the-number.bat) | Guess the secret number from 1 to 100 in as few tries as you can. |
| [`magic-8-ball.bat`](scripts/fun/magic-8-ball.bat) | Ask the Magic 8-Ball a yes/no question. |
| [`matrix-rain.bat`](scripts/fun/matrix-rain.bat) | Displays a slow, full-window Matrix-style number rain. |
| [`rick-roll.bat`](scripts/fun/rick-roll.bat) | Opens a very important and urgent message in your browser. |
| [`roll-dice.bat`](scripts/fun/roll-dice.bat) | Rolls dice written in standard notation, like 2d6+3. |
| [`text-to-speech.bat`](scripts/fun/text-to-speech.bat) | Speaks any text you type using Windows text-to-speech. |
| [`wargames.bat`](scripts/fun/wargames.bat) | Simulates the WOPR terminal sequence from the movie WarGames (1983). |

## How the scripts are built

- **Standalone.** Each script works on its own: no shared library, nothing to
  set up first.
- **Everything is a `.bat`.** When a script needs PowerShell, the PowerShell is
  embedded in the `.bat` file itself and targets Windows PowerShell 5.1, which
  ships with Windows.
- **Self-documenting.** The header at the top of each file says what it does
  and how to run it.

## Contributing

1. Copy [`scripts/templates/script-template.bat`](scripts/templates/script-template.bat)
   and fill in the header.
2. Add a row to the matching table above.
3. Run `count-scripts.bat update` to refresh the script total.
4. Run `tests\run-tests.bat`.

More detail: [contributing](docs/contributing.md) ·
[naming conventions](docs/naming-conventions.md) ·
[script template](docs/script-template.md)

## Submodules

Outside script collections live under `submodules/` as Git submodules.
To check them for upstream updates without moving the pinned commits:

```bat
check-submodule-updates.bat
```

## License

[MIT](LICENSE). See also
[windows11-scripts](https://github.com/shoober420/windows11-scripts/tree/main).
