#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: circa 2006 (forked from .bashrc)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn
#
#  https://www.linkedin.com/in/HariSekhon
#

# ============================================================================ #
#                              G i t H u b   C L I
# ============================================================================ #

bash_tools="${bash_tools:-$(dirname "${BASH_SOURCE[0]}")/..}"

if [ -f ~/.github_token  ]; then
    GITHUB_TOKEN="$(cat ~/.github_token)"
    export GITHUB_TOKEN
fi

if ! type basedir &>/dev/null; then
    # shellcheck disable=SC1090,SC1091
    . "$bash_tools/.bash.d/functions.sh"
fi

if type -P gh &>/dev/null; then
    autocomplete gh -s
fi

# workaround for OSC keystrokes leak in GNU screen after ollama requests terminal colour coding but stops reading
# before the Terminal response can make it back through screen
#
# See HariSekhon/Knowledge-Base page on GNU screen:
#
#   https://github.com/HariSekhon/Knowledge-Base/blob/main/screen.md
#
gh(){
    if is_in_screen; then
        TERM=dumb command gh "$@"
    else
        command gh "$@"
    fi
}

# find out who your 'gh' CLI is authenticating as - useful if you have multiple Personal Access Tokens for different environments
alias githubwhoami='github_api.sh /user | jq -r .login'
alias ghwhoami='github_api.sh /user | jq -r .login'

# set location where you check out all the github repos
export github=~/github

alias prbrowse='gh pr view --web'  # uses GitHub CLI
alias prb=prbrowse

alias ghw='github_workflows'
alias wf='cd $(git_root)/.github/workflows/'

# much quicker to just 'cd $github; f <pattern>'
#githubls(){
#    # GitHub is svn compatible, use this to list files remotely
#    svn ls "https://github.com/$1.git/branches/master/"
#}
#githubgrep(){
#    for repo in $(sed 's/#.*//;s/:.*//;/^[[:space:]]*$/d' "$srcdir/setup/repos.txt"); do
#        githubls "HariSekhon/$repo"
#    done |
#    grep "$@"
#}

github_owner_repo(){
    git remote -v | awk '/github.com/{print $2}' | head -n1 | git_repo_strip
}
github_user_repo(){
    github_owner_repo
}

github_repo(){
    github_user_repo | sed 's|.*/||'
}

alias pr=github_pull_request_create.sh
