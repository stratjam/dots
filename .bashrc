#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

export EDITOR=nvim
export MANPAGER='nvim +Man!'

# terminal-wakatime setup
export PATH="$HOME/.wakatime:$PATH"
eval "$(terminal-wakatime init)"

function lastret {
	RET=$?
	[[ $RET != "0" ]] && printf "[$RET] "
}

if [[ $TERM == "linux" ]]; then
	ARROW="→"
else
	ARROW=">"
fi

PS1='\[\033[1;35m\]┌─[\[\033[33m\]\t\[\033[35m\]]─[\[\033[33m\]\u@\h\[\033[35m\]]─[\[\033[33m\]\w\[\033[35m\]]\n\[\033[1;35m\]└─$ARROW \[\033[31m\]$(lastret)\[\033[33m\]$ \[\033[0m\]'
PS2='\[\033[1;36m\]$ \[\033[0m\]'
