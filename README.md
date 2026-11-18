# Dotfiles

These are my dotfiles for setting up a Linux account to my liking.

## Installation

1. Install the dotfiles utility [rcm](https://github.com/thoughtbot/rcm)
2. Clone this repo to `~/.dotfiles`
3. Run `rcup` from the cloned directory
4. Install applications configured and used by these dotfiles:
  - [zsh](https://www.zsh.org/)
  - [Oh My Zsh](https://ohmyz.sh/)
  - [alacritty](https://github.com/alacritty/alacritty)
  - [ripgrep](https://github.com/BurntSushi/ripgrep)
  - [zoxide](https://github.com/ajeetdsouza/zoxide)
  - [fzf](https://github.com/junegunn/fzf)
  - [atuin](https://github.com/atuinsh/atuin)
  - [starship](https://starship.rs/)
  - [1password](https://1password.com/)
  - [tlp](https://linrunner.de/tlp/index.html)

   On Debian 13, the shell tools used by `zshrc` are packaged (Oh My Zsh is
   installed with its own script, 1Password from its own apt repo):
   ```sh
   sudo apt install zsh starship zoxide fzf neovim ripgrep
   chsh -s /usr/bin/zsh
   ```

   atuin: Debian's package (18.6) is too old for `config/atuin/config.toml`
   (`daemon-fuzzy` search and daemon `autostart`). Install the release binary
   into `~/.atuin/bin` instead, which `zshrc` puts on `PATH`. Avoid atuin's
   `curl | sh` installer: it appends to `~/.zshrc`, which is a symlink into
   this repo. Install or update (set `V` to the latest release):
   ```sh
   V=18.23.0; T=atuin-x86_64-unknown-linux-gnu.tar.gz
   cd "$(mktemp -d)"
   curl -fLO https://github.com/atuinsh/atuin/releases/download/v$V/$T
   curl -fLO https://github.com/atuinsh/atuin/releases/download/v$V/$T.sha256
   sha256sum -c $T.sha256 && tar -xzf $T
   mkdir -p ~/.atuin/bin && install -m 755 */atuin ~/.atuin/bin/atuin
   printf '%s\n' 'case ":${PATH}:" in *:"$HOME/.atuin/bin":*) ;; *) export PATH="$HOME/.atuin/bin:$PATH" ;; esac' > ~/.atuin/bin/env
   ```

## Neovim

`config/nvim` uses helix keymaps (`lua/helix.lua`, selection-first, emulated
with visual mode; `v` enters select mode; multiple selections through
multicursor.nvim) and Zed's One Dark theme
(`colors/zed-onedark.lua`). It works with Debian 13's neovim (0.10). Plugins
are installed by lazy.nvim on first start, and treesitter parsers are compiled
with `gcc`. Language servers are started when installed (`rust-analyzer`,
`ruff`, `pyright` or `pylsp`, `clangd`, `lua-language-server`,
`bash-language-server`, `vscode-json-language-server`).

Avro schemas (`*.avsc`) open as JSON, and the JSON language server validates
them against SchemaStore's Avro schema. Debian doesn't package that server, so
install it with npm:

```sh
sudo apt install npm
sudo npm install -g vscode-langservers-extracted
```

## Private PyPI tokens from 1Password

`zshrc` wraps `poetry`, `poem` and `tox` in `op run`, which sets the
`POETRY_HTTP_BASIC_*` credentials from the 1Password references in
`config/op/poetry.env`. tox only passes variables listed in `pass_env` to the
commands it runs, so install tox with the `tox-poetry-auth` plugin, which adds
`POETRY_HTTP_BASIC_*` to `pass_env` of every tox environment:

```sh
uv tool install tox --with ~/.config/op/tox-poetry-auth
```

## Desktop (sway)

The sway desktop configs (sway, waybar, foot, swaylock) are under `config/`.
Packages, extra install steps (Nerd Font, monitor layout) and an explanation
of every change are in [config/sway/SETUP.md](config/sway/SETUP.md).

## Files outside ~

rcm does not track files outside the home directory. To keep track of such
files even if they are manually manged, I have added them under `tag-global`.

## box

`yb` (`local/bin/yb`) starts [box](https://box.dev) with each coding
agent's settings from the dotfiles mounted only where that agent runs:

- `yb agent`: `config/box/agent-settings.json` as agent Code's
  managed settings (`/etc/agent-code/managed-settings.json`).
- `yb agent`: `config/agent/agent.json` as agent's config
  (`~/.config/agent/agent.json` in the box) and
  `config/box/agent-notify/tui.js` as a TUI plugin
  (`~/.config/agent/plugins/box-notify/`).
  agent runs with `--standalone` (a private server): all boxes share
  `~/.local/state/agent/service.json` but not a network, so two boxes using
  agent's background service keep shutting down each other's.
- `yb`, `yb shell`, `yb run` and `yb fork`: both, since either agent may be
  started there.
- Other agents (`yb agent`, ...): none.

The agent settings' hooks and the agent plugin send a terminal notification
(OSC 777) when the agent finishes or needs attention (agent v2: a turn ends,
or it asks for a permission or answer), and foot's `[desktop-notifications]` section turns
that into a sound on the host. Ordinary terminal bells stay silent.

`yb` resolves the rcm symlinks before mounting, because their targets in
`~/.dotfiles` aren't in the box (box's `--agent-config` would copy a
dangling link).
