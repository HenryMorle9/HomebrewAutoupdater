# Homebrew Autoupdater

A small macOS `launchd` setup that runs Homebrew maintenance once a week:

- `brew update`
- `brew upgrade`
- `brew cleanup`

It installs a per-user `LaunchAgent`, so the job runs in your user session without needing to keep a terminal open.

## What it does

This project includes:

- `homebrew-weekly.zsh` to run the Homebrew commands with timestamped logging
- `install.sh` to install and load the `launchd` job
- `uninstall.sh` to remove the job
- `launchd/local.homebrew.autoupdater.plist.template` as the `launchd` template

## Default schedule

The included configuration runs every Sunday at `03:00` local time.

`launchd` will also run missed calendar jobs after wake, so if your Mac is asleep at the scheduled time, the task should run the next time the machine wakes up.

## Requirements

- macOS
- Homebrew installed and working
- A user-owned Homebrew installation

This project supports both Apple Silicon and Intel Homebrew paths by setting:

```sh
/opt/homebrew/bin
/usr/local/bin
```

## Install

Clone or copy this project, then run:

```sh
chmod +x homebrew-weekly.zsh install.sh uninstall.sh
./install.sh
```

To install it and trigger a run immediately:

```sh
./install.sh --run-now
```

The installer creates and loads:

```sh
~/Library/LaunchAgents/local.homebrew.autoupdater.plist
```

## How to use it

After installation, no terminal needs to stay open. `launchd` handles the schedule automatically.

Useful commands:

Run the script manually:

```sh
./homebrew-weekly.zsh
```

Reinstall after changing the template:

```sh
./install.sh
```

Remove the scheduled job:

```sh
./uninstall.sh
```

## Verify it is loaded

You can confirm the agent is installed with:

```sh
launchctl print gui/$(id -u)/local.homebrew.autoupdater
```

If it is loaded correctly, you should see:

- the job label `local.homebrew.autoupdater`
- the script path
- the configured log paths
- the calendar trigger for Sunday at 03:00

## Logs

Output is written to:

- `~/Library/Logs/homebrew-autoupdater.log`
- `~/Library/Logs/homebrew-autoupdater.error.log`

These are the first places to check if a scheduled run fails.

## Customizing the schedule

Edit:

```sh
launchd/local.homebrew.autoupdater.plist.template
```

Change the `StartCalendarInterval` values, then reinstall:

```sh
./install.sh
```

For example, the current schedule is:

```xml
<dict>
  <key>Weekday</key>
  <integer>0</integer>
  <key>Hour</key>
  <integer>3</integer>
  <key>Minute</key>
  <integer>0</integer>
</dict>
```

In `launchd`, `Weekday` `0` and `7` both mean Sunday.

## Permissions and troubleshooting

Homebrew should normally run as your regular user, not through `sudo`.

If Homebrew fails with a message like:

```sh
/opt/homebrew/Cellar is not writable
```

fix the ownership once:

```sh
sudo chown -R "$(whoami)" /opt/homebrew/Cellar
```

Why this matters:

- the scheduled job runs in the background as your user
- it cannot reliably stop and ask for a password during a weekly unattended run
- if permissions are wrong, the job will fail and log the error instead

If Homebrew itself works when you run these commands manually:

```sh
brew update
brew upgrade
brew cleanup
```

then this scheduler should work too.

## Repository layout

```text
.
├── README.md
├── homebrew-weekly.zsh
├── install.sh
├── uninstall.sh
└── launchd
    └── local.homebrew.autoupdater.plist.template
```

## Notes

- The script continues through all three Homebrew commands and exits non-zero if any step fails.
- Logs are timestamped so scheduled runs are easy to inspect.
- The current setup was verified successfully after fixing Homebrew ownership.
