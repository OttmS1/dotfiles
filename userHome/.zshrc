export ZSH="$HOME/.oh-my-zsh"
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow'

plugins=()

ZSH_THEME="{{THEME_NAME}}"

DISABLE_AUTO_TITLE="true"

COMPLETION_WAITING_DOTS="false"


zstyle ':omz:plugins:*' aliases no

alias startssh='eval "$(ssh-agent -s)"'

alias e='exit'
alias c='clear && lsd -l'

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main cursor)
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[comment]='fg={{FOCUS_BG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[alias]='fg={{CMD_COLOR}}'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg={{CMD_COLOR}}'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg={{CMD_COLOR}}'
ZSH_HIGHLIGHT_STYLES[function]='fg={{CMD_COLOR}}'
ZSH_HIGHLIGHT_STYLES[command]='fg={{CMD_COLOR}}'
ZSH_HIGHLIGHT_STYLES[precommand]='fg={{CMD_COLOR}},italic'
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg={{DIR_COLOR}},italic'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg={{ACCENT_COLOR}}'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg={{ACCENT_COLOR}}'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg={{ACCENT_COLOR}}'
ZSH_HIGHLIGHT_STYLES[builtin]='fg={{CMD_COLOR}}'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg={{CMD_COLOR}}'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg={{CMD_COLOR}}'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg={{SEPARATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]='fg={{SEPARATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter-unquoted]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]='fg={{SEPARATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]='fg={{SEPARATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]='fg={{SEPARATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[command-substitution-quoted]='fg={{STRING_COLOR}}'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter-quoted]='fg={{STRING_COLOR}}'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg={{STRING_COLOR}}'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument-unclosed]='fg={{INDICATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg={{STRING_COLOR}}'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument-unclosed]='fg={{INDICATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[rc-quote]='fg={{STRING_COLOR}}'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument-unclosed]='fg={{INDICATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[assign]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[named-fd]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[numeric-fd]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg={{ERROR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[path]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[path_pathseparator]='fg={{SEPARATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]='fg={{SEPARATOR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[globbing]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg={{ACCENT_COLOR}}'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-unclosed]='fg={{ERROR_COLOR}}'
ZSH_HIGHLIGHT_STYLES[redirection]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[arg0]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[default]='fg={{FG_COLOR}}'
ZSH_HIGHLIGHT_STYLES[cursor]='standout'


#unalias g
source ~/.local/bin/bashmarks.sh
#source ~/.local/bin/install_packages.sh
source $ZSH/oh-my-zsh.sh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
export PATH="$HOME/.local/bin:$PATH"
export LS_COLORS="di=1;38;5;{{LSD_DIR}}:ex=38;5;{{LSD_EXEC}}:ln=38;5;{{LSD_LINK}}:or=1;38;5;{{LSD_ORPHAN}}:mi=38;5;{{LSD_ORPHAN}}:pi=38;5;{{LSD_PIPE}}:so=38;5;{{LSD_SOCK}}:bd=38;5;{{LSD_BLK}}:cd=38;5;{{LSD_CHR}}:*.zip=38;5;{{LSD_ARCHIVE}}:*.tar=38;5;{{LSD_ARCHIVE}}:*.tar.gz=38;5;{{LSD_ARCHIVE}}:*.tgz=38;5;{{LSD_ARCHIVE}}:*.gz=38;5;{{LSD_ARCHIVE}}:*.bz2=38;5;{{LSD_ARCHIVE}}:*.xz=38;5;{{LSD_ARCHIVE}}:*.zst=38;5;{{LSD_ARCHIVE}}:*.7z=38;5;{{LSD_ARCHIVE}}:*.rar=38;5;{{LSD_ARCHIVE}}:*.jpg=38;5;{{LSD_IMAGE}}:*.jpeg=38;5;{{LSD_IMAGE}}:*.png=38;5;{{LSD_IMAGE}}:*.gif=38;5;{{LSD_IMAGE}}:*.svg=38;5;{{LSD_IMAGE}}:*.webp=38;5;{{LSD_IMAGE}}:*.bmp=38;5;{{LSD_IMAGE}}:*.ico=38;5;{{LSD_IMAGE}}:*.mp3=38;5;{{LSD_AUDIO}}:*.flac=38;5;{{LSD_AUDIO}}:*.wav=38;5;{{LSD_AUDIO}}:*.ogg=38;5;{{LSD_AUDIO}}:*.m4a=38;5;{{LSD_AUDIO}}:*.opus=38;5;{{LSD_AUDIO}}:*.mp4=38;5;{{LSD_VIDEO}}:*.mkv=38;5;{{LSD_VIDEO}}:*.avi=38;5;{{LSD_VIDEO}}:*.mov=38;5;{{LSD_VIDEO}}:*.webm=38;5;{{LSD_VIDEO}}:*.flv=38;5;{{LSD_VIDEO}}:*.pdf=38;5;{{LSD_DOC}}:*.doc=38;5;{{LSD_DOC}}:*.docx=38;5;{{LSD_DOC}}:*.odt=38;5;{{LSD_DOC}}:*.txt=38;5;{{LSD_DOC}}:*.md=38;5;{{LSD_DOC}}:*.py=38;5;{{LSD_CODE}}:*.js=38;5;{{LSD_CODE}}:*.ts=38;5;{{LSD_CODE}}:*.jsx=38;5;{{LSD_CODE}}:*.tsx=38;5;{{LSD_CODE}}:*.sh=38;5;{{LSD_CODE}}:*.bash=38;5;{{LSD_CODE}}:*.zsh=38;5;{{LSD_CODE}}:*.c=38;5;{{LSD_CODE}}:*.cpp=38;5;{{LSD_CODE}}:*.h=38;5;{{LSD_CODE}}:*.rs=38;5;{{LSD_CODE}}:*.go=38;5;{{LSD_CODE}}:*.lua=38;5;{{LSD_CODE}}:*.vim=38;5;{{LSD_CODE}}:*.yaml=38;5;{{LSD_CONFIG}}:*.yml=38;5;{{LSD_CONFIG}}:*.json=38;5;{{LSD_CONFIG}}:*.toml=38;5;{{LSD_CONFIG}}:*.ini=38;5;{{LSD_CONFIG}}:*.conf=38;5;{{LSD_CONFIG}}:*.env=38;5;{{LSD_CONFIG}}"
