function get_host {
	echo '@'$HOST
}

roundLeft=$''
roundRight=$''
sharpLeft=$''
sharpRight=$''

PROMPT="%F{{{zsh.primary_bg}}}$roundLeft%f%K{{{zsh.primary_bg}}} %~ %k%F{{{zsh.primary_bg}}}$sharpRight%f "
# RPROMPT="%F{{{zsh.dark_bg}}}$sharpLeft%f%K{{{zsh.dark_bg}}} $(git_prompt_info)%F{{{zsh.primary_bg}}}$sharpLeft%f%k%K{{{zsh.primary_bg}}} $(get_host) %k%F{{{zsh.primary_bg}}}$roundRight%f"

ZSH_THEME_GIT_PROMPT_DIRTY="%{{{zsh.git_dirty}}}✗%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_PREFIX=""
ZSH_THEME_GIT_PROMPT_SUFFIX=""
