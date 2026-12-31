# blood-agents

Shows the AI agent sessions running on your computer, such as Claude Code, Codex and Ollama, in one terminal screen on macOS, Linux and Windows. It only reads information, and sends nothing off your computer.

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

The installers check each download's SHA-256 and don't need administrator rights. Set `INSTALL_DIR` to choose another folder. To uninstall, delete `blood-agents` from `~/.local/bin`, or `%LOCALAPPDATA%\Programs\blood-agents` on Windows.

| System | Needs |
|---|---|
| macOS 15 or newer | Apple Silicon or Intel |
| Linux, x86-64 or arm64 | glibc 2.34 or newer (Ubuntu 22.04, Debian 12, Fedora 35), with `ps` |
| Windows 10 or 11 | x86-64; experimental, because Blood's Windows support is |

It uses `curl` to ask Ollama which models are loaded.

## Use

Run `blood-agents`. Sessions that need you come first, then the ones that are working. Use `↑` `↓` to move, `/` to filter and `q` to quit.

| Agent | What it shows |
|---|---|
| Claude Code | Working, idle or needs you, with the session's name and folder |
| Codex | Working or idle, with its title and folder |
| Ollama | Models in memory, and `ollama run` chats |
| Gemini, Cursor, Copilot, OpenCode, Aider, Goose, Amp, Crush, Qwen, Droid, Kiro, Hermes, Pi | That it is running, and its folder |

It doesn't show chats in desktop apps or on the web.

Add `--once` to print one reading as text and exit.

## Differences between systems

- **Linux:** CPU is each process's average since it started, because that is what `ps` reports.
- **Windows:** the list refreshes every 5 seconds instead of 2. Folders appear only for Claude Code, and Codex shows as "running", without its title.

## Build from source

Install [Blood](https://github.com/anomalyco/blood#get-started) 0.0.28, then:

```sh
blood test
blood build agents.main -o blood-agents
```

Every push is built, tested and run on all the systems above. Pushing a tag such as `v0.1.0` publishes a release.
