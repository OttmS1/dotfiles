function get_host {
	echo '@'$HOST
}

roundLeft=$''
roundRight=$''
sharpLeft=$''
sharpRight=$''

PROMPT="%F{{{ZSH_PRIMARY_BG}}}$roundLeft%f%K{{{ZSH_PRIMARY_BG}}} %~ %k%F{{{ZSH_PRIMARY_BG}}}$sharpRight%f "
RPROMPT="%F{{{ZSH_DARK_BG}}}$sharpLeft%f%K{{{ZSH_DARK_BG}}} $(git_prompt_info)%F{{{ZSH_PRIMARY_BG}}}$sharpLeft%f%k%K{{{ZSH_PRIMARY_BG}}} $(get_host) %k%F{{{ZSH_PRIMARY_BG}}}$roundRight%f"

ZSH_THEME_GIT_PROMPT_DIRTY="%{{{ZSH_GIT_DIRTY}}}✗%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_PREFIX=""
ZSH_THEME_GIT_PROMPT_SUFFIX=""
