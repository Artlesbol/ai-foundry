#!/usr/bin/env bash
# Integration test using real plugins and an isolated HOME. Requires Git, Zsh and GitHub.
set -euo pipefail

if ! command -v zsh >/dev/null || ! git --version >/dev/null 2>&1; then
  printf '测试需要预先安装 Zsh 和 Git。\n' >&2
  exit 1
fi
setup=$(cd "$(dirname "$0")/.." && pwd)/scripts/bootstrap/setup-zsh.sh
tmp=$(mktemp -d "${TMPDIR:-/tmp}/ai-foundry-test.XXXXXXXX")
trap 'rm -r -- "$tmp" </dev/null' EXIT
export HOME="$tmp/test home"
unset ZSH ZSH_CUSTOM ZDOTDIR ZSH_COMPDUMP ZSH_CACHE_DIR XDG_CACHE_HOME
mkdir -p "$HOME"
cd "$HOME"

"$setup" --no-chsh
zsh -ic '
  (( $+functions[omz] && $+functions[_zsh_autosuggest_start] &&
     $+functions[_zsh_highlight] && $+functions[compdef] )) || exit 1
  [[ ${_comps[chatblade]} == _chatblade ]]
'
cp .zshrc first-run
"$setup" --no-chsh
cmp first-run .zshrc
if compgen -G '.zshrc.ai-foundry.bak.*' >/dev/null; then exit 1; fi

# Preserve a linked configuration, including an existing Oh My Zsh setup.
mv .zshrc first-config
cat > original <<'ZSHRC'
export PRESERVED_SETTING=yes
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git zsh-autosuggestions)
zstyle ':omz:update' mode disabled
source "$ZSH/oh-my-zsh.sh"
ZSHRC
cp original user-config
ln -s user-config .zshrc
"$setup" --no-chsh
[[ -L .zshrc ]]
cmp original user-config.ai-foundry.bak.*
zsh -ic '
  [[ $PRESERVED_SETTING == yes && -z $ZSH_THEME ]] || exit 1
  (( $+functions[_zsh_highlight] && $+functions[_zsh_autosuggest_start] ))
'

# An incomplete managed block must never swallow the user's settings.
printf '# >>> ai-foundry zsh >>>\n' >> .zshrc
cp .zshrc incomplete
if "$setup" --no-chsh >log 2>&1; then exit 1; fi
grep -q '标记不完整' log
cmp incomplete .zshrc
printf 'Zsh 配置测试通过。\n'
