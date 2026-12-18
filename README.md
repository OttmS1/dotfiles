# dotfiles

My Hyprland setup, themed with [themeux](https://github.com/OttmS1/themeux). `userHome/` holds templates that mirror `$HOME`, and `themes/` holds the color themes.

## Setup

Install themeux first, then:

```sh
git clone --recurse-submodules <this repo> ~/.config/themeux
cd ~/.config/themeux
sudo pacman -S --needed $(grep -v cbonsai pkglist)   # cbonsai is in the AUR
make install                                         # zsh-reload, used by the zsh hook
themeux apply lotus-extra
```

Before applying:

- Keep the clone at `~/.config/themeux`, since the themes' wallpaper paths point there.
- Install oh-my-zsh first. Its installer refuses to run once `apply` has created `~/.oh-my-zsh`.
- `apply` replaces existing files like `~/.zshrc` with symlinks, so back up what you want to keep.
- Rename `userHome/.config/zen/<profile>/` to your Zen profile folder.

`make zen-autoconfig` (needs root) lets Zen reload `userChrome.css` live.
