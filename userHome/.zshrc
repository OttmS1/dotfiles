export ZSH="$HOME/.oh-my-zsh"
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow'

plugins=()

ZSH_THEME="themeux"

DISABLE_AUTO_TITLE="true"

COMPLETION_WAITING_DOTS="false"


zstyle ':omz:plugins:*' aliases no

alias startssh='eval "$(ssh-agent -s)"'
alias encros="WEBKIT_DISABLE_DMABUF_RENDERER=1 ./Downloads/en-croissant_0.15.0_amd64.AppImage"

alias e='exit'
alias c='clear && lsd -l'
alias vpy='./.venv/bin/python'
alias editConf="nvim ~/.config/themeux/userHome"
alias rice='bash ~/.local/bin/rice'   # themeux renders it without the executable bit

# Re-source config when we receive SIGUSR1
TRAPUSR1() {
  source ~/.zshrc
  # On NixOS oh-my-zsh loads from /etc/zshrc, so re-sourcing ~/.zshrc doesn't
  # reload the theme. Source it directly when it lives in $ZSH_CUSTOM (no-op on Arch).
  [[ -n $ZSH_CUSTOM && -f $ZSH_CUSTOM/themes/$ZSH_THEME.zsh-theme ]] \
    && source $ZSH_CUSTOM/themes/$ZSH_THEME.zsh-theme
  zle && zle reset-prompt   # redraw the prompt if we're sitting at one
}

# Keep a list of interactive shells so we only signal those
mkdir -p ~/.cache/zsh-pids
touch ~/.cache/zsh-pids/$$
zshexit() { rm -f ~/.cache/zsh-pids/$$ }

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main cursor)
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[comment]='fg={{syntax.focus_bg}}'
ZSH_HIGHLIGHT_STYLES[alias]='fg={{syntax.cmd}}'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg={{syntax.cmd}}'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg={{syntax.cmd}}'
ZSH_HIGHLIGHT_STYLES[function]='fg={{syntax.cmd}}'
ZSH_HIGHLIGHT_STYLES[command]='fg={{syntax.cmd}}'
ZSH_HIGHLIGHT_STYLES[precommand]='fg={{syntax.cmd}},italic'
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg={{syntax.dir}},italic'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg={{syntax.accent}}'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg={{syntax.accent}}'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg={{syntax.accent}}'
ZSH_HIGHLIGHT_STYLES[builtin]='fg={{syntax.cmd}}'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg={{syntax.cmd}}'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg={{syntax.cmd}}'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg={{syntax.separator}}'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]='fg={{syntax.separator}}'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter-unquoted]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]='fg={{syntax.separator}}'
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]='fg={{syntax.separator}}'
ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]='fg={{syntax.separator}}'
ZSH_HIGHLIGHT_STYLES[command-substitution-quoted]='fg={{syntax.string}}'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter-quoted]='fg={{syntax.string}}'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg={{syntax.string}}'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument-unclosed]='fg={{syntax.indicator}}'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg={{syntax.string}}'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument-unclosed]='fg={{syntax.indicator}}'
ZSH_HIGHLIGHT_STYLES[rc-quote]='fg={{syntax.string}}'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument-unclosed]='fg={{syntax.indicator}}'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[assign]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[named-fd]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[numeric-fd]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg={{syntax.error}}'
ZSH_HIGHLIGHT_STYLES[path]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[path_pathseparator]='fg={{syntax.separator}}'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]='fg={{syntax.separator}}'
ZSH_HIGHLIGHT_STYLES[globbing]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg={{syntax.accent}}'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-unclosed]='fg={{syntax.error}}'
ZSH_HIGHLIGHT_STYLES[redirection]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[arg0]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[default]='fg={{syntax.fg}}'
ZSH_HIGHLIGHT_STYLES[cursor]='standout'

export PATH=/opt/cuda/bin:$PATH
export CUDA_HOME=/opt/cuda


#unalias g
[[ -f ~/.local/bin/bashmarks.sh ]] && source ~/.local/bin/bashmarks.sh
#source ~/.local/bin/install_packages.sh
source $ZSH/oh-my-zsh.sh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
export PATH="$HOME/gitclones/github/iarcapp/flutter/bin:$HOME/.local/bin:$PATH"
export LS_COLORS="di=1;38;5;{{lsd.dir}}:ex=38;5;{{lsd.exec}}:ln=38;5;{{lsd.link}}:or=1;38;5;{{lsd.orphan}}:mi=38;5;{{lsd.orphan}}:pi=38;5;{{lsd.pipe}}:so=38;5;{{lsd.sock}}:bd=38;5;{{lsd.blk}}:cd=38;5;{{lsd.chr}}:*.zip=38;5;{{lsd.archive}}:*.tar=38;5;{{lsd.archive}}:*.tar.gz=38;5;{{lsd.archive}}:*.tgz=38;5;{{lsd.archive}}:*.gz=38;5;{{lsd.archive}}:*.bz2=38;5;{{lsd.archive}}:*.xz=38;5;{{lsd.archive}}:*.zst=38;5;{{lsd.archive}}:*.7z=38;5;{{lsd.archive}}:*.rar=38;5;{{lsd.archive}}:*.jpg=38;5;{{lsd.image}}:*.jpeg=38;5;{{lsd.image}}:*.png=38;5;{{lsd.image}}:*.gif=38;5;{{lsd.image}}:*.svg=38;5;{{lsd.image}}:*.webp=38;5;{{lsd.image}}:*.bmp=38;5;{{lsd.image}}:*.ico=38;5;{{lsd.image}}:*.mp3=38;5;{{lsd.audio}}:*.flac=38;5;{{lsd.audio}}:*.wav=38;5;{{lsd.audio}}:*.ogg=38;5;{{lsd.audio}}:*.m4a=38;5;{{lsd.audio}}:*.opus=38;5;{{lsd.audio}}:*.mp4=38;5;{{lsd.video}}:*.mkv=38;5;{{lsd.video}}:*.avi=38;5;{{lsd.video}}:*.mov=38;5;{{lsd.video}}:*.webm=38;5;{{lsd.video}}:*.flv=38;5;{{lsd.video}}:*.pdf=38;5;{{lsd.doc}}:*.doc=38;5;{{lsd.doc}}:*.docx=38;5;{{lsd.doc}}:*.odt=38;5;{{lsd.doc}}:*.txt=38;5;{{lsd.doc}}:*.md=38;5;{{lsd.doc}}:*.py=38;5;{{lsd.code}}:*.js=38;5;{{lsd.code}}:*.ts=38;5;{{lsd.code}}:*.jsx=38;5;{{lsd.code}}:*.tsx=38;5;{{lsd.code}}:*.sh=38;5;{{lsd.code}}:*.bash=38;5;{{lsd.code}}:*.zsh=38;5;{{lsd.code}}:*.c=38;5;{{lsd.code}}:*.cpp=38;5;{{lsd.code}}:*.h=38;5;{{lsd.code}}:*.rs=38;5;{{lsd.code}}:*.go=38;5;{{lsd.code}}:*.lua=38;5;{{lsd.code}}:*.vim=38;5;{{lsd.code}}:*.yaml=38;5;{{lsd.config}}:*.yml=38;5;{{lsd.config}}:*.json=38;5;{{lsd.config}}:*.toml=38;5;{{lsd.config}}:*.ini=38;5;{{lsd.config}}:*.conf=38;5;{{lsd.config}}:*.env=38;5;{{lsd.config}}"
