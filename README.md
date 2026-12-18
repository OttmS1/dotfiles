# themeux

Apply a color theme across every config in `userHome/` with one command:

```sh
themeux apply <theme>
```

Each file in `userHome/` is a template that mirrors `$HOME`. `apply` fills in its
`{{table.key}}` placeholders from `themes/<theme>.toml` and writes the results to
`active/`. It then symlinks each one into `$HOME` and runs the reload hooks in
`hooks.toml`. Run `themeux help` for every command.

## Requirements

Required by themeux itself:

| Package | Why |
|---|---|
| `bash` ≥ 5, `coreutils`, `findutils`, `grep`, `sed`, `diffutils` | `main.sh` |
| `python3` ≥ 3.11 | parses TOML with `tomllib` (theme files, hooks) |
| `make`, `git` | install, cloning the grub-theme submodule |

Optional:

| Package | Used by |
|---|---|
| `matugen` | `themeux generate-from <wallpaper>` |

Programs the bundled templates configure. Install the ones you use; templates for
programs you don't have are linked anyway and simply go unused:

- **Wayland:** `hyprland`, `hyprpaper`, `quickshell`
- **Terminal / shell:** `alacritty`, `tmux`, `zsh`, [oh-my-zsh](https://ohmyz.sh), `zsh-syntax-highlighting`, `lsd`, `fd`, `fzf`
- **Apps:** `neovim` (lazy.nvim bootstraps itself on first start), `rofi`, `btop`, `spotify-player`, `zen-browser`
- **Font:** Iosevka Nerd Font (`ttf-iosevka-nerd`)

On Arch, most of these are one `pacman -S`. `quickshell`, `zen-browser-bin` and
`spotify-player` come from the AUR.

## Setup

```sh
# install themeux first (git clone <themeux repo> && cd themeux && make install)
git clone --recurse-submodules <this repo> ~/.config/themeux
cd ~/.config/themeux
make install            # installs zsh-reload into ~/.local/bin
themeux list
themeux apply tokyonight
```

Things to know before the first `apply`:

- **Keep the clone at `~/.config/themeux`.** The `wallpaper` paths in
  `themes/*.toml` use that location. If you clone it elsewhere, update them
  (or regenerate the theme with `themeux generate-from`).
- **Install oh-my-zsh first.** `apply` creates `~/.oh-my-zsh/themes/`, and the
  oh-my-zsh installer refuses to run once `~/.oh-my-zsh` exists.
- **Existing files get replaced.** `apply` overwrites any existing file at a
  templated path (for example `~/.zshrc`) with a symlink. Back up anything you
  want to keep.
- **Rename the browser profile folder.** `userHome/.config/zen/<profile>/` uses
  this machine's profile folder name. Rename it to match yours (see `about:profiles`).
- `~/.local/bin` must be on your `PATH`. The bundled `.zshrc` adds it.
- If you cloned without `--recurse-submodules`, run `git submodule update --init`
  to get the grub theme.

### Browser live reload (optional)

Zen only picks up `userChrome.css` changes live once the autoconfig loader is
installed. This needs root:

```sh
make zen-autoconfig         # ZEN_DIR defaults to /opt/zen-browser-bin
```

## Layout

```
userHome/        templates, mirroring $HOME
themes/          <name>.toml themes, template.theme, walls/ wallpapers
hooks.toml       reload commands run after apply
themeux.ignore   userHome/ paths to skip
autoconfig/      Zen loader for live userChrome.css reload (make zen-autoconfig)
zsh-reload.sh    re-sources open zsh shells (make install)
```
