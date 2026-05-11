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
export LS_COLORS="di=1;38;5;{{LSD_ACCENT}}:ex=38;5;{{LSD_PERM_EXEC}}:ln=38;5;{{LSD_DATE_DAY}}:or=38;5;{{LSD_GIT_DELETED}}:mi=38;5;{{LSD_GIT_DELETED}}:pi=38;5;{{LSD_GIT_MODIFIED}}:so=38;5;{{LSD_GIT_NEW}}:bd=38;5;{{LSD_USER}}:cd=38;5;{{LSD_GROUP}}"
