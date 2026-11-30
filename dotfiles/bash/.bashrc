#!/usr/bin/env bash
#
# Best bashrc in history
#

# If not running interactively, don't do anything
[[ -n $PS1 ]] || return

# -- Environment

# Set environment and configure bash
HISTCONTROL='ignoredups'
HISTSIZE=5000
HISTFILESIZE=5000

# Shell Options
shopt -s autocd
shopt -s cdspell
shopt -s checkwinsize
shopt -s dirspell
shopt -s extglob

# Aliases
alias hl='rg --passthru'
alias n='nvim'
alias ls='eza -1'
alias lsa='eza -a1'
alias lsla='eza -la1'

# Aliases (if applicable)
grep --color=auto < /dev/null &>/dev/null &&
    alias grep='grep --color=auto'



# -- Git Aliases
# alias nb='git checkout -b "$USER-$(date +%s)"' # new branch
# alias ga='git add . --all'
# alias gb='git branch'
# alias gc='git clone'
# alias gci='git commit -a'
# alias gco='git checkout'
# alias gd="git diff ':!*lock'"
# alias gdf='git diff' # git diff (full)
# alias gi='git init'
# alias gl='git log'
# alias gp='git push origin HEAD'
# alias gr='git rev-parse --show-toplevel' # git root
# alias gs='git status'
# alias gt='git tag'
# alias gu='git pull' # gu = git update

# # because `master` is sometimes `main` (or others), these must be functions.
# gmb() { # git main branch
# 	local main
# 	main=$(git symbolic-ref --short refs/remotes/origin/HEAD)
# 	main=${main#origin/}
# 	[[ -n $main ]] || return 1
# 	echo "$main"
# }
#
# # show the diff from inside a branch to the main branch
# gbd() { # git branch diff
# 	local mb
# 	mb=$(gmb) || return 1
# 	git diff "$mb..HEAD"
# }
#
# # checkout the main branch and update it
# gcm() { # git checkout $main
# 	local mb
# 	mb=$(gmb) || return 1
# 	git checkout "$mb" && git pull
# }
#
# # merge the main branch into our branch
# gmm() { # git merge $main
# 	local mb
# 	mb=$(gmb) || return 1
# 	git merge "$mb"
# }
#
nsh() {
  if (( $# != 1 )); then
    echo 'Usage: nsh <package_name>'
    return 1
  fi
  printf 'nix shell nixpkgs#%s\n' "$1"
  IN_NIX_SHELL="nix shell" nix shell "nixpkgs#$1"
}

# -- Prompt logic

# change the prompt colors to a theme
# there are 116 possible themes - themes are 0-115
prompt-set-theme() {
	local theme=${1:-0}
	local j=0
	for ((i = theme; i <= 255; i += 30)); do
		PROMPT_COLORS[j]=$'\e[38;5;'${i}m
		((j++))
	done
}

prompt-init() {
	local red=$'\e[31m'
	local reset=$'\e[0m'
	local bold=$'\e[1m'

	# get host info only once
	local uname=$(uname | tr '[:upper:]' '[:lower:]')
    local shell_name=${IN_DEVENV_SHELL:-${IN_NIX_SHELL:-${SHELL##*/} \\v}}

	# Construct the prompt:
	# [(exit code)] <user> - <hostname> <uname> <cwd> [git branch] <$|#>
	PS1=''

	# exit code of last process
	PS1='$(c=$?;((c!=0))&&echo "[\['"$red"'\]$c\['"$reset"'\]]-")'

	# username (red for root)
	PS1+='[\[${PROMPT_COLORS[0]}\]\['"$bold"'\]'
	PS1+='$(((UID==0))&&echo "\['"$red"'\]")\u\['"$reset"'\]]-'

	# hostname
	PS1+='[\[${PROMPT_COLORS[3]}\]\h\['"$reset"'\]]-'

	# shell
	PS1+='[\[${PROMPT_COLORS[2]}\]'"$shell_name"'\['"$reset"'\]]-'

	# cwd
	PS1+='[\[${PROMPT_COLORS[5]}\]\w\['"$reset"'\]]'

	# git branch
	PS1+='$(b=$(git rev-parse --abbrev-ref HEAD 2>/dev/null);[[ -n $b ]]'
	PS1+='&&echo -n "\[${PROMPT_COLORS[2]}\]-[\[${PROMPT_COLORS[3]}\]'
	PS1+='git:$b\[${PROMPT_COLORS[2]}\]] ")'

	# prompt character
	PS1+='\[${PROMPT_COLORS[0]}\]\n  \$\['"$reset"'\] '

	# initalize a basic theme just to ensure some colors are set
	prompt-set-theme 0
}

prompt-update() {
	local user=$USER
	local host=${HOSTNAME%%.*}

	# get the PWD from the prompt as that handles escaping dangerous chars
	# for us
	local s='\w'
	local pwd=${s@P}

	# update title bar
	local ssh=
	[[ -n $SSH_CLIENT ]] && ssh='[ssh] '
	printf '\e]0;%s%s@%s:%s\a' "$ssh" "$user" "$host" "$pwd"
}

PROMPT_COLORS=()
PROMPT_COMMAND=prompt-update
PROMPT_DIRTRIM=6

prompt-init
prompt-set-theme 129

# -- Useful functions

# Print all 256 colors
colors() {
	local i
	for i in {0..255}; do
		printf '\e[38;5;%dmcolor %d\n' "$i" "$i"
	done
	printf '\e[0m'
}

# # Open the current path or file in GitHub
gho() {
	local file=$1
	local remote=${2:-origin}

	# get the git root dir, branch, and remote URL
	local gr=$(git rev-parse --show-toplevel)
	local branch=$(git rev-parse --abbrev-ref HEAD)
	local url=$(git config --get "remote.$remote.url")

	[[ -n $gr && -n $branch && -n $remote ]] || return 1

	# construct the path
	local path=${PWD/#$gr/}
	[[ -n $file ]] && path+=/$file

	# extract the username and repo name
	local a
	IFS=:/ read -r -a a <<< "$url"
	local len=${#a[@]}
	local user=${a[len-2]}
	local repo=${a[len-1]%.git}

	url="https://github.com/$user/$repo/tree/$branch$path"
	echo "$url"
	xdg-open "$url"
}

# Platform-independent interfaces

# print a rainbow if truecolor is available to the terminal
truecolor-rainbow() {
	local i r g b
	for ((i = 0; i < 77; i++)); do
		r=$((255 - (i * 255 / 76)))
		g=$((i * 510 / 76))
		b=$((i * 255 / 76))
		((g > 255)) && g=$((510 - g))
		printf '\033[48;2;%d;%d;%dm ' "$r" "$g" "$b"
	done
	printf '\e[0m\n'
}

# integrations
source <(fzf --bash)
export FZF_DEFAULT_OPTS="--style minimal --color 16 --layout=reverse --height 30% --preview='bat -p --color=always {}'"
export FZF_CTRL_R_OPTS="--style minimal --color 16 --info inline --no-sort --no-preview"
_fzf_compgen_path() {
    fd --follow --exclude ".git" . "$1"
}
_fzf_compgen_dir() {
    fd --type d --hidden --follow --exclude ".git" . "$1"
}

eval "$(devenv hook bash)"
eval "$(zoxide init bash --cmd cd)"

# return success no matter what

true
