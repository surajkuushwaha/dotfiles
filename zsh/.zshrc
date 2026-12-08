# Enable Powerlevel10k instant prompt. Should stay close to the top of $ZDOTDIR/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
# load theme
ZSH_THEME="powerlevel10k/powerlevel10k"

# plugins
plugins=(git z zsh-syntax-highlighting zsh-autosuggestions)

source $ZSH/oh-my-zsh.sh
source $ZDOTDIR/.zsh/catppuccin_mocha-zsh-syntax-highlighting.zsh

# Set up fzf key bindings and fuzzy completion
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
source <(fzf --zsh)

# Catppuccin Mocha theme for fzf
export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4"



# zsh plugin

# open zed code editor using zed .
alias zed="open -a /Applications/Zed.app -n"

# start the dev server - manly for the node or ts projects
ddev() {
  local cmd
  if [ -f "pnpm-lock.yaml" ]; then
    cmd="pnpm run dev"
  elif [ -f "bun.lock" ]; then
    cmd="bun run dev"
  elif [ -f "package-lock.json" ]; then
    cmd="npm run dev"
  else
    return
  fi
  if [ -f ".infisical.json" ]; then
    infisical run --env=development --command="$cmd"
  else
    eval "$cmd"
  fi
}
dev() {
  if [ -f "pnpm-lock.yaml" ]; then
    pnpm run dev
  fi
  if [ -f "bun.lock" ]; then
    bun run dev
  fi
  if [ -f "package-lock.json" ]; then
    npm run dev
  fi
}
alias inano='nano $(fzf --preview="batcat --color=always {}")'

# eza aliasesd
alias l="eza -l --icons --git -a"
alias lt="eza --tree --level=2 --long --icons --git"
alias ltree="eza --tree --level=2  --icons --git"


# git alias
alias gbc='git checkout -b'
alias gst='git status'
alias gl='git log --oneline --graph --decorate'
alias glo='git log --oneline'
alias igbc='git checkout $(git for-each-ref --sort=-committerdate --format "%(refname:short)" refs/heads/ | fzf)'
igpc() {
  if [[ $# -gt 0 ]]; then gh pr checkout "$@"; return; fi
  local pr
  pr=$(gh pr list --limit 100 --json number,title,headRefName,author \
    --template '{{range .}}{{printf "#%v\t%s\t%s\t@%s\n" .number .headRefName .title .author.login}}{{end}}' \
    | column -t -s $'\t' | fzf --prompt='PR> ') || return
  gh pr checkout "${${pr%% *}#\#}"
}
alias gc="git commit -m"
alias gca="git commit -a -m"
alias gp="git push origin HEAD"
alias gpu="git pull origin"
alias gdiff="git diff"
alias gco="git checkout"
alias gb='git branch'
alias gba='git branch -a'
alias gadd='git add'
alias ga='git add -p'
alias gcoall='git checkout -- .'
alias gr='git remote -v'
alias gre='git reset'
alias glog="git log --graph --topo-order --pretty='%w(100,0,6)%C(yellow)%h%C(bold)%C(black)%d %C(cyan)%ar %C(green)%an%n%C(bold)%C(white)%s %N' --abbrev-commit"
alias gbv='git branch -vv --list $(git branch --show-current)'

# docker aliases
alias dcu='docker compose up'
alias dcd='docker compose down'

# process aliases
# show memory usage of top 21 processes
psm() {
  ps -eo pid,%cpu,rss,comm | sort -rk 3 | head -n 21 | \
  awk 'NR==1 {printf "%-8s %-10s %-10s %s\n", "PID", "CPU(%)", "RAM(MB)", "COMMAND"; next}
       {printf "PID: %-8s CPU: %-10s %%  RAM: %-10.2f MB  PATH: %s\n", $1, $2, $3/1024, $4}'
}
# show cpu usage of top 21 processes
psc() {
  ps -eo pid,%cpu,rss,comm | sort -rk 2 | head -n 21 | \
  awk 'NR==1 {printf "%-8s %-10s %-10s %s\n", "PID", "CPU(%)", "RAM(MB)", "COMMAND"; next}
       {printf "PID: %-8s CPU: %-10s %%  RAM: %-10.2f MB  PATH: %s\n", $1, $2, $3/1024, $4}'
}

# GCP workspace VM (infra/gcp/workspace). Project and zone come from the local
# `workspace` gcloud configuration, so no IDs live in this file.
ws() {
  local vm="workspace"
  local gc=(gcloud --configuration=workspace compute instances)
  case "$1" in
    start)  "${gc[@]}" start "$vm" && echo "Started $vm. Connect: ws ssh" ;;
    stop)   "${gc[@]}" stop "$vm" ;;
    status) "${gc[@]}" describe "$vm" --format='value(status)' ;;
    ssh)    ssh "$vm" ;;
    *)      echo "usage: ws {start|stop|status|ssh}"; return 1 ;;
  esac
}

# tmux aliases
tmuxcopy() {
    local pane

    pane=$(
        tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index} #{window_name}' |
        fzf --prompt="Select pane: " --height=40%
    ) || return

    pane=$(echo "$pane" | awk '{print $1}')

    tmux capture-pane -p -S - -t "$pane" | pbcopy

    echo "✅ Copied logs from $pane to clipboard"
}
alias tcopy='tmuxcopy'

q() { opencode run "$*"; }



# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f $ZDOTDIR/.p10k.zsh ]] || source $ZDOTDIR/.p10k.zsh

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
export PATH=$HOME/.local/bin:$PATH

_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)           fzf "$@" --preview 'tree -C {} | head -200' ;;
    *)            fzf "$@" ;;
  esac
}

# NODE VERSION MANAGERS
# fnm (Homebrew on macOS; install-linux.sh puts it in ~/.local/share/fnm on Linux)
FNM_PATH="$HOME/.local/share/fnm"
[ -d "$FNM_PATH" ] && export PATH="$FNM_PATH:$PATH"
if command -v fnm >/dev/null 2>&1; then
  eval "`fnm env`"
fi
# ---

sk() {
  local script="$HOME/Personal/dotfiles/automation/personal/current-project.sh"
  "$script" "$@"
}

cx() {
  local base="$HOME/Personal/dotfiles/automation/culturex"
  case "${1:-}" in
    recreate) shift; "$base/recreate-testing-branch.sh" "$@" ;;
    *)       "$base/start-dev.sh" "$@" ;;
  esac
}

source "$HOME/Personal/dotfiles/automation/personal/gh-account.zsh"

# ── Helpers ──
gh-feat()    { git checkout development && git pull && git checkout -b "feat/$1"; }
gh-hotfix()  { git checkout main && git pull && git checkout -b "hotfix/$1"; }
alias prw='gh pr view --web'

# ── Optional: production promotion via CLI ──
alias pr-dashboard='gh pr create -B main -H development -t "RELEASE: Dashboard → Production" -b "Auto-generated via gh CLI."'
alias pr-server='gh pr create -B main -H development -t "RELEASE: Server → Production" -b "Auto-generated via gh CLI."'
alias pr-pdf='gh pr create -B main -H development -t "RELEASE: PDF Service → Production" -b "Auto-generated via gh CLI."'
alias pr-creator='gh pr create -B main -H development -t "RELEASE: Creator Service → Production" -b "Auto-generated via gh CLI."'
alias pr-worker='gh pr create -B main -H development -t "RELEASE: Worker Service → Production" -b "Auto-generated via gh CLI."'
alias pr-analytics='gh pr create -B main -H development -t "RELEASE: Analytics Service → Production" -b "Auto-generated via gh CLI."'
alias pr-superadmin='gh pr create -B main -H development -t "RELEASE: Super Admin → Production" -b "Auto-generated via gh CLI."'

# Sync main → development (after a hotfix lands on main)
alias pr-sync='gh pr create -B development -H main -t "SYNC: main → development" -b "Auto-generated via gh CLI."'

export PATH=$PATH:$HOME/.spicetify

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"
eval "$(atuin init zsh)"
\

# yazi
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}
