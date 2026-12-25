---
name: nvim-healthcheck
description: Check the Neovim config for problems - abandoned or duplicate plugins, version mismatches, missing highlighting, broken settings, keymap conflicts and missing tools - then propose fixes. Read this skill when the user asks to review, clean up, upgrade or healthcheck their Neovim config or plugins, or says Neovim is broken after an upgrade.
---

# Neovim Healthcheck

`check.sh` collects facts and changes nothing in the config. You judge the facts, then propose fixes.

## Run

```bash
bash .agents/skills/nvim-healthcheck/check.sh
```

- Takes about 10 seconds. Needs `nvim`, `git`, `gh` (logged in), `brew` and `python3`.
- Read the config as well (`config/nvim`). The script cannot see intent.
- Check for an existing plan in `docs/plans/` first.

## Judge the Facts

### Plugins

- **Archived or no push for a year**: look for a maintained fork. Read its README and changelog before you recommend it. A finished plugin with no open problems can stay.
- **Renamed**: update the name. There is no change in behaviour.
- **Dead**: loaded, but nothing uses it. Look for sources that are not enabled, colorschemes that are not set, and a `pcall` that hides a failed load.
- **Duplicate**: Neovim, `mini.nvim` or `snacks.nvim` already does it. A maintained plugin that works is a weak reason to move.
- **Unused**: command history does not show keymap use. Ask before you call a plugin unused.
- **Before you remove a plugin**, read its `ftdetect`, `ftplugin`, `indent` and `plugin` directories. Old Vim plugins often do more than their name says.

### Highlighting

- A parser with no highlight query gives a file with no colours, because Tree-sitter turns off Vim syntax. Add the language to the install list in `treesitter.lua`.
- A query error means that the parser is older than the queries. Install the parser again.
- `ts=true` does not prove that highlighting works. Count the captures.

### Keymaps

- A keymap that is the start of a longer keymap waits for `timeoutlen`.
- Some waits are intentional, for example `gc` and `gcc`. Report the ones that slow a common key.
- Look for plugin defaults that hide built-in keys.

### Tools

- Install a missing tool and add it to the setup files (`config/brew/Brewfile`, `scripts/setup-uv.sh`), or remove it from the config.
- Test a new formatter on a real sample. `prettier` damages Jinja templates.

### Known noise

- The script hides the `perl`, `ruby` and `node` providers, `luarocks`, and disabled `snacks` modules
- `snacks` image warnings (`mmdc`, `latex`), unless you want images in documents
- `gdscript` cannot connect when Godot is not open

## Neovim Upgrades

- Before the upgrade, read `news.txt` for each new version and compare it with the config.
- Try the config on the new version first: `mise x neovim@VERSION -- nvim`.
- Keep the old version: `HOMEBREW_NO_INSTALL_CLEANUP=1 brew upgrade neovim`.
- After the upgrade, start Neovim once and let the parsers install. Two instances at the same time break the downloads.

## Fix

- Write the findings as a plan with the `plan-create` skill. Ask before you edit the config.
- Record the behaviour before a change and compare it after, for example by typing keys with `nvim_feedkeys` in a headless instance.
- Run `check.sh` again after the fixes.
