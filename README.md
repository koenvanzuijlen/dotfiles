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

chezmoi configures Claude Code, Claude Desktop, and Copilot CLI. Each item has one source:

| Item | Source |
|---|---|
| Global instructions | `.chezmoitemplates/writing-style.md` |
| MCP servers | `.chezmoidata/ai.yaml` |
| Claude Code plugins | `.chezmoidata/ai.yaml` |
| Skills | `dot_claude/skills/` |

chezmoi changes only the MCP servers and plugins that `ai.yaml` lists. When you delete an entry from `ai.yaml`, also remove the server or plugin in each app.

To add a skill:

1. Create `dot_claude/skills/<name>/SKILL.md`.
1. Link the skill for Copilot CLI:

   ```sh
   mkdir -p private_dot_copilot/skills
   echo "../../.claude/skills/<name>" > private_dot_copilot/skills/symlink_<name>
   ```

1. Check the result with `chezmoi diff`, and run `chezmoi apply`.

## Manual steps

- **Claude Desktop:** the app has no file for global instructions. Paste the content of `.chezmoitemplates/writing-style.md` into *Settings → Profile → personal preferences*. This setting syncs with your account, so do it once.
