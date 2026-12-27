# Starship, with two things powerlevel10k did and starship has no setting for
# in zsh: git runs in the background, and old prompts shrink to the symbol.
#
# shellcheck shell=bash disable=all

(( $+commands[starship] )) || { RPROMPT=; return 0 }
eval "$(starship init zsh)"
RPROMPT=
PROMPT2='%_> '

zmodload zsh/system
autoload -Uz add-zsh-hook add-zle-hook-widget


# Git in the background
# ---------------------------------------------
# $_prompt_git replaces the \x1f that starship.toml leaves for it.
typeset -g _prompt_git= _prompt_git_fd=
typeset -gA _prompt_git_seen  # directory -> its last git text
PROMPT='${"'$PROMPT'"/'$'\x1f''/$_prompt_git}'
typeset -g _prompt_full=$PROMPT

_prompt_git_start() {
	PROMPT=$_prompt_full
	_prompt_git=$_prompt_git_seen[$PWD]
	if [[ -n $_prompt_git_fd ]]; then
		zle -F $_prompt_git_fd
		exec {_prompt_git_fd}<&-
	fi
	exec {_prompt_git_fd}< <(starship prompt --profile git 2>/dev/null)
	zle -F $_prompt_git_fd _prompt_git_done
}

_prompt_git_done() {
	setopt local_options extended_glob
	local fd=$1 text= chunk
	while sysread -i $fd chunk; do text+=$chunk; done
	zle -F $fd
	exec {fd}<&-
	_prompt_git_fd=
	text=${${text#$'\n'}//\*##/\*}  # starship starts with a newline
	_prompt_git_seen[$PWD]=$text
	[[ $text == $_prompt_git ]] && return
	_prompt_git=$text
	zle reset-prompt
}
add-zsh-hook precmd _prompt_git_start


# Old prompts
# ---------------------------------------------
_prompt_shrink() {
	PROMPT='%F{7}󱙝 %f '
	(( ${STARSHIP_CMD_STATUS:-0} )) && PROMPT='%F{1}󱙝 %f '
	zle reset-prompt
}
add-zle-hook-widget zle-line-finish _prompt_shrink

# ctrl-c skips zle-line-finish
TRAPINT() {
	zle && _prompt_shrink
	return $(( 128 + $1 ))
}
