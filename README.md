# Dotfiles

Personal dotfiles, managed using [chezmoi](https://www.chezmoi.io/).

## Setup

1. Install chezmoi (`pacman -S chezmoi` or `brew install chezmoi`).
1. Copy chezmoi data file from the example (`cp -i chezmoidata.toml.example chezmoidata.toml`).
1. Set the correct values in `chezmoidata.toml`.
1. Run `chezmoi apply` to set up the dotfiles for your machine.

## Brewfile

On macOS, chezmoi writes `dot_Brewfile` to `~/.Brewfile`. Homebrew uses this path as the global Brewfile. The Brewfile lists only taps, formulae, and casks.

To install all packages from the Brewfile on a new Mac, run:

```sh
brew bundle --global
```

To update the Brewfile after you install or remove packages:

1. Write the installed taps, formulae, and casks to `~/.Brewfile`:

   ```sh
   brew bundle dump --global --force --tap --formula --cask --no-describe
   ```

   The dump includes only the formulae that you installed yourself, not their dependencies.
1. Copy the file into the chezmoi source directory with `chezmoi re-add ~/.Brewfile`.
1. Check the changes with `git diff` in the chezmoi source directory, and commit them.

## AI tools

[Rulesync](https://github.com/dyoshikawa/rulesync) generates the global files for Claude Code and Copilot CLI. chezmoi writes the rulesync source to `~/.config/rulesync`, and runs `rulesync generate` when the source changes. chezmoi also adds the MCP servers to Claude Desktop, because rulesync does not support that app.

| Item | Source | Used by |
|---|---|---|
| Global instructions | `dot_config/rulesync/dot_rulesync/rules/writing-style.md` | Claude Code, Copilot CLI |
| Skills | `dot_config/rulesync/dot_rulesync/exact_skills/<name>/SKILL.md` | Claude Code, Copilot CLI |
| MCP servers | `dot_config/rulesync/dot_rulesync/private_mcp.jsonc.tmpl` | Claude Code, Copilot CLI, Claude Desktop |
| Plugins | `dot_config/rulesync/dot_rulesync/permissions.jsonc` | Claude Code |
| Permission modes | `dot_config/rulesync/dot_rulesync/permissions.jsonc` | Claude Code, Copilot CLI |
| Rulesync version | `dot_config/mise/config.toml` | |

Edit the source, check the result with `chezmoi diff`, and run `chezmoi apply`.

Rulesync owns the instruction files, skills, and MCP servers of Claude Code and Copilot CLI. Rulesync removes the ones that are not in the source, for example a server that you add with `claude mcp add --scope user`. Rulesync keeps the skills that Claude Code downloads from claude.ai. chezmoi also replaces the server list in Claude Desktop.

Each `SKILL.md` starts with this header:

```yaml
---
name: my-skill
description: What the skill does and when to use it
targets: ["*"]
---
```

## Manual steps

- **Claude Desktop:** the app has no file for global instructions. Paste the content of `dot_config/rulesync/dot_rulesync/rules/writing-style.md`, without the header, into *Settings → Profile → personal preferences*. This setting syncs with your account, so do it once.
