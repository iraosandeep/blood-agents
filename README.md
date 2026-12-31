# blood-agents

Shows the AI agent sessions running on your computer, such as Claude Code, Codex and Ollama, in one terminal screen on macOS, Linux and Windows. It can also stop them, and tell you when one finishes. It sends nothing off your computer.

![blood-agents previewing a session, then stopping the idle ones](docs/demo.gif)

Written in [Blood](https://github.com/anomalyco/blood).

## Install

macOS and Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/iraosandeep/blood-agents/main/install.sh | sh
```

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/iraosandeep/blood-agents/main/install.ps1 | iex
```

The installers check each download's SHA-256 and don't need administrator rights. Set `INSTALL_DIR` to choose another folder.

| System | Needs |
|---|---|
| macOS 15 or newer | Apple Silicon or Intel |
| Linux, x86-64 or arm64 | glibc 2.34 or newer (Ubuntu 22.04, Debian 12, Fedora 35), with `ps` |
| Windows 10 or 11 | x86-64; experimental, because Blood's Windows support is |

It uses `curl` to ask Ollama which models are loaded.

## Commands

| Command | What it does |
|---|---|
| `blood-agents help` | Lists every command, option and key |
| `blood-agents version` | Prints the version |
| `blood-agents update` | Installs the latest version. Add `--check` to only look, or `--force` to reinstall |
| `blood-agents uninstall` | Removes the program |

Versions before 0.3.0 don't have these commands. To update one, run the install command again.

## Use

Run `blood-agents`. Sessions that need you come first, then the ones that are working.

| Key | Action |
|---|---|
| `↑` `↓` | Move |
| `Enter` | Preview the last few messages |
| `x` | Stop the session, after asking |
| `X` | Stop every session idle for over 2 hours, after showing the list |
| `c` | Copy the command that resumes the session |
| `o` | Open its folder in your editor |
| `n` | Turn notifications off or on |
| `/` | Filter |
| `q` | Quit |

| Agent | What it shows |
|---|---|
| Claude Code | Working, idle or needs you, with the session's name, folder, tokens and estimated cost |
| Codex | Working or idle, with its title, folder and tokens |
| OpenCode | Working or idle, with its title, folder, tokens, and cost if OpenCode recorded one (needs `sqlite3`) |
| Ollama | Models in memory, and `ollama run` chats |
| Gemini, Cursor, Copilot, Aider, Goose, Amp, Crush, Qwen, Droid, Kiro, Hermes, Pi | That it is running, and its folder |

It doesn't show chats in desktop apps or on the web.

Add `--once` to print one reading as text and exit, or `--idle-hours 5` to change the 2 hours.

![A preview of the last messages in a session](docs/screenshot-preview.png)

![Confirming before stopping idle sessions](docs/screenshot-stop.png)

- **Stopping:** the session is asked to quit, and you can force it if it doesn't within 5 seconds. Helper processes it leaves running are stopped too. It stays in the list as "stopped" until you quit, so you can still copy its resume command. For a loaded Ollama model, stopping unloads the model.
- **Notifications:** these come only while `blood-agents` is open, when a session finishes or needs you. Linux needs `notify-send`.
- **Cost:** for Claude Code this is an estimate from Anthropic's API prices on 31 December 2026. On a subscription you don't pay it per session.
- **Editor:** `o` uses the editor the session runs in, then VS Code, Cursor or Zed. Set `BLOOD_AGENTS_EDITOR` to choose another.
- **Copying on Linux** needs `wl-copy`, `xclip` or `xsel`.

## Differences between systems

- **Linux:** CPU is each process's average since it started, because that is what `ps` reports.
- **Windows:** the list refreshes every 5 seconds instead of 2. Folders appear only for Claude Code, and Codex shows as "running", without its title. Stopping is always forced, because Windows has no way to ask.

## Build from source

Install [Blood](https://github.com/anomalyco/blood#get-started) 0.0.28, then:

```sh
blood test
blood build agents.main -o blood-agents
```

Every push is built, tested and run on all the systems above. Pushing a tag such as `v0.1.0` publishes a release.

The recording uses invented data. To make it again, run `docs/demo/record.sh`, which needs Docker.
