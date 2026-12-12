#!/usr/bin/env bash
# Install an interactive Zsh environment for the user running this script.
set -euo pipefail

fail() {
  printf '错误：%s\n' "$*" >&2
  exit 1
}

change_shell=1
while (( $# )); do
  case "$1" in
    --no-chsh) change_shell=0 ;;
    -h|--help)
      printf '用法：%s [--no-chsh]\n' "$0"
      printf '安装 Zsh、Oh My Zsh、Tab 补全、历史建议和语法高亮。\n'
      printf '默认切换当前用户的登录 Shell，--no-chsh 跳过切换。\n'
      exit 0 ;;
    *) fail "未知参数 $1，请使用 --help 查看用法。" ;;
  esac
  shift
done

if (( EUID == 0 )) && [[ -n ${SUDO_USER:-} && $SUDO_USER != root ]]; then
  fail "请用目标用户直接运行脚本，安装系统软件时会按需调用 sudo。"
fi

system=$(uname -s)
run_as_root() {
  if (( EUID == 0 )); then
    "$@"
  else
    command -v sudo >/dev/null || fail "缺少 sudo，请先让管理员安装所需的系统软件。"
    sudo "$@"
  fi
}

install_dependencies() {
  local -a packages=()
  command -v zsh >/dev/null || packages+=(zsh)
  git --version >/dev/null 2>&1 || packages+=(git)

  if [[ $system == Darwin ]]; then
    (( ${#packages[@]} )) || return 0
    command -v brew >/dev/null || fail "请先安装 Homebrew 或手动安装 ${packages[*]}。"
    brew install "${packages[@]}"
    return
  fi

  local needs_chsh=0
  if (( change_shell )) && ! command -v chsh >/dev/null; then
    needs_chsh=1
  fi
  (( ${#packages[@]} || needs_chsh )) || return 0
  if command -v apt-get >/dev/null; then
    (( ! needs_chsh )) || packages+=(passwd)
    run_as_root apt-get update
    run_as_root apt-get install -y "${packages[@]}"
  elif command -v dnf >/dev/null; then
    (( ! needs_chsh )) || packages+=(util-linux-user)
    run_as_root dnf install -y "${packages[@]}"
  elif command -v pacman >/dev/null; then
    (( ! needs_chsh )) || packages+=(util-linux)
    run_as_root pacman -S --needed "${packages[@]}"
  else
    fail "请先用系统包管理器安装 Git、Zsh 和 chsh，再重新运行。"
  fi
}

# Stage each checkout beside its destination so an interrupted fetch is retryable.
stage=
cleanup() {
  if [[ -n $stage ]]; then rm -r -- "$stage"; fi
}
trap cleanup EXIT

install_repo() {
  local repo=$1 rev=$2 dest=$3 entry=$4
  if [[ -e $dest || -L $dest ]]; then
    [[ -e $dest/$entry ]] || fail "$dest 已存在但缺少 $entry，已保留原目录。"
    printf '复用 %s\n' "$dest"
    return
  fi

  printf '安装 %s\n' "$repo"
  mkdir -p "$(dirname "$dest")"
  stage=$(mktemp -d "$dest.tmp.XXXXXXXX")
  git init -q "$stage"
  git -C "$stage" remote add origin "https://github.com/$repo.git"
  git -C "$stage" fetch -q --depth=1 origin "$rev"
  git -C "$stage" checkout -q --detach "$rev"
  [[ -e $stage/$entry ]] || fail "$repo 未找到 $entry。"
  mv "$stage" "$dest"
  stage=
}

configure_zsh() {
  local rc=${ZDOTDIR:-$HOME}/.zshrc backup
  if [[ -L $rc ]]; then
    [[ -f $rc ]] || fail "$rc 链接无效，已保留原链接。"
    rc=$(zsh -fc 'print -r -- "${1:A}"' -- "$rc")
  fi
  [[ ! -e $rc || -f $rc ]] || fail "$rc 不是普通文件。"
  mkdir -p "$(dirname "$rc")"
  stage=$(mktemp -d "$rc.tmp.XXXXXXXX")

  # Put extra completions on fpath before any existing call to compinit.
  {
    printf '# >>> ai-foundry completions >>>\n'
    # shellcheck disable=SC2016 # Expand fpath at Zsh startup, not in this Bash process.
    printf 'fpath=(%q "${fpath[@]}")\n' "$plugins_dir/zsh-completions/src"
    printf '# <<< ai-foundry completions <<<\n'
    if [[ -f $rc ]]; then
      # Preserve user settings and replace only our own complete blocks.
      awk '
        /^# >>> ai-foundry (completions|zsh) >>>$/ {
          if (block) exit 1
          block = $4
          next
        }
        /^# <<< ai-foundry (completions|zsh) <<<$/ {
          if (block != $4) exit 1
          block = ""
          next
        }
        !block { print }
        END { if (block) exit 1 }
      ' "$rc" || fail "$rc 中的 ai-foundry 标记不完整，已保留原文件。"
    fi
    printf '# >>> ai-foundry zsh >>>\n'
    printf 'if (( ! $+functions[omz] )); then\n'
    printf '  export ZSH=%q\n' "$omz_dir"
    cat <<'ZSHRC'
  : "${ZSH_THEME=robbyrussell}"
  (( ${+plugins} )) || plugins=(git)
  zstyle ':omz:update' mode disabled
  source "$ZSH/oh-my-zsh.sh"
fi
ZSHRC
    # Existing plugin managers may already have loaded these. Highlighting goes last.
    printf '(( $+functions[_zsh_autosuggest_start] )) || source %q\n' \
      "$plugins_dir/zsh-autosuggestions/zsh-autosuggestions.zsh"
    printf '(( $+functions[_zsh_highlight] )) || source %q\n' \
      "$plugins_dir/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
    printf '# <<< ai-foundry zsh <<<\n'
  } > "$stage/zshrc"

  zsh -fn "$stage/zshrc" || fail "Zsh 语法检查失败，未替换 $rc。"
  if [[ -f $rc ]]; then
    if cmp -s "$rc" "$stage/zshrc"; then
      printf '配置已是最新 %s\n' "$rc"
      return
    fi
    backup=$(mktemp "$rc.ai-foundry.bak.XXXXXXXX")
    cp -p "$rc" "$backup"
    printf '原配置已备份到 %s\n' "$backup"
  fi
  mv "$stage/zshrc" "$rc"
  printf '已配置 %s\n' "$rc"
}

set_login_shell() {
  local user current candidate
  user=$(id -un)
  if [[ $system == Darwin ]]; then
    current=$(dscl . -read "/Users/$user" UserShell | awk '{print $2}') || current=
  elif command -v getent >/dev/null; then
    current=$(getent passwd "$user" | cut -d: -f7) || current=
  fi
  current=${current:-${SHELL:-}}
  if [[ ${current##*/} == zsh && -x $current ]]; then
    printf '默认登录 Shell 已是 %s\n' "$current"
    return
  fi
  command -v chsh >/dev/null || fail "找不到 chsh，配置已完成，登录 Shell 未切换。"
  for candidate in "$(command -v zsh)" /bin/zsh /usr/bin/zsh; do
    if [[ -x $candidate ]] && grep -Fxq "$candidate" /etc/shells; then
      printf '将 %s 的登录 Shell 从 %s 切换到 %s，可能需要输入账户密码。\n' "$user" "$current" "$candidate"
      chsh -s "$candidate" || fail "配置已完成，切换失败。请在交互终端运行 chsh -s $candidate。"
      return
    fi
  done
  fail "未在 /etc/shells 找到可用的 Zsh，配置已完成，登录 Shell 未切换。"
}

install_dependencies
zsh --version
git --version
umask 077
omz_dir=${ZSH:-$HOME/.oh-my-zsh}
plugins_dir=${ZSH_CUSTOM:-$omz_dir/custom}/plugins
install_repo ohmyzsh/ohmyzsh 8e3f188f0163b652e8c899bc47aae5ba66cfce45 \
  "$omz_dir" oh-my-zsh.sh
install_repo zsh-users/zsh-completions 28c5bdcaf81bb89e56d0df8267d822c3b8aed9e0 \
  "$plugins_dir/zsh-completions" src
install_repo zsh-users/zsh-autosuggestions e52ee8ca55bcc56a17c828767a3f98f22a68d4eb \
  "$plugins_dir/zsh-autosuggestions" zsh-autosuggestions.zsh
install_repo zsh-users/zsh-syntax-highlighting db085e4661f6aafd24e5acb5b2e17e4dd5dddf3e \
  "$plugins_dir/zsh-syntax-highlighting" zsh-syntax-highlighting.zsh

configure_zsh
if (( change_shell )); then
  set_login_shell
  printf '请重新登录使默认 Shell 生效。当前终端可运行 exec zsh -l。\n'
else
  printf '已跳过登录 Shell 切换。当前终端可运行 exec zsh -l。\n'
fi
