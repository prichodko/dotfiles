#!/usr/bin/env bash

set -euo pipefail

test_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
test_git="$(command -v git)"
test_home="$(mktemp -d)"
trap 'rm -rf "$test_home"' EXIT
clean_env=(env -i HOME="$test_home" PATH=/usr/bin:/bin)
shell_dir="$test_home/.config/shell"
bin="$test_home/bin"
plugins="$test_home/homebrew/opt"

mkdir -p "$bin" "$shell_dir" "$test_home/homebrew/share/zsh/site-functions" \
  "$plugins/fzf-tab/share/fzf-tab" "$plugins/zsh-syntax-highlighting/share/zsh-syntax-highlighting"
for file in common.sh zsh.sh bash.sh; do
  ln -s "$test_root/user/common/.config/shell/$file" "$shell_dir/$file"
done
ln -s "$test_root/user/common/.zshenv" "$test_home/.zshenv"

cat > "$test_home/checks.sh" <<'SH'
fail() {
  printf 'shell-startup.test (%s): %s\n' "${ZSH_VERSION:+zsh }${ZSH_VERSION:-bash $BASH_VERSION}" "$*" >&2
  exit 1
}

check_path() {
  local duplicates
  duplicates=$(printf '%s\n' "$PATH" | tr ':' '\n' | sort | uniq -d)
  [[ -z "$duplicates" ]] || fail "duplicate PATH entries: $duplicates"
  [[ ":$PATH:" == *":$HOME/.local/bin:"* ]] || fail 'missing ~/.local/bin'
}
SH
source "$test_home/checks.sh"

for file in .zshrc .zprofile .bashrc .bash_profile; do
  [[ ! -e "$test_root/$file" ]] || fail "obsolete startup file: $file"
done

test_shims() {
  local shims="$1/shims"
  shift
  mkdir -p "$shims"
  cat > "$shims/machine-test-tool" <<'SH'
#!/bin/sh
echo managed-tool
SH
  chmod +x "$shims/machine-test-tool"

  "${clean_env[@]}" "$@" EXPECTED="$shims" zsh -d <<'ZSH'
source "$HOME/checks.sh"
source "$HOME/.zshenv"
source "$HOME/.zshenv"
[[ "$path[1]" == "$EXPECTED" ]] || fail "expected $EXPECTED first, got $path[1]"
[[ "$(command -v machine-test-tool)" == "$EXPECTED/machine-test-tool" ]] || fail 'wrong shim'
[[ "$(machine-test-tool)" == managed-tool ]] || fail 'shim did not run'
[[ ":$PATH:" != *":$HOME/.cargo/bin:"* ]] || fail 'unexpected Cargo directory'
check_path
ZSH
}

test_shims "$test_home/.local/share/mise"
test_shims "$test_home/xdg/mise" XDG_DATA_HOME="$test_home/xdg"
test_shims "$test_home/custom" XDG_DATA_HOME="$test_home/xdg" MISE_DATA_DIR="$test_home/custom"

# Only agent commands get Bash word splitting, even when scripts inherit the same environment.
probe='value="one path"; set -- $value; print -r -- $#'
printf '%s\n' "$probe" > "$test_home/split.zsh"
[[ "$("${clean_env[@]}" zsh -d -c "$probe")" == 1 ]] || fail 'plain zsh split a path'
for agent in CLAUDECODE CODEX_THREAD_ID; do
  agent_zsh=("${clean_env[@]}" "$agent=1" zsh -d)
  [[ "$("${agent_zsh[@]}" -c "$probe")" == 2 ]] || fail "$agent command lost word splitting"
  [[ "$("${agent_zsh[@]}" "$test_home/split.zsh")" == 1 ]] || fail "$agent script split a path"
  [[ "$("${agent_zsh[@]}" -ic "$probe" </dev/null)" == 1 ]] || fail "$agent interactive shell split a path"
done

# Stub external tools and check plugin load order as each plugin starts.
cat > "$shell_dir/platform.sh" <<'SH'
[[ -z "${MACHINE_PLATFORM_SHELL_INITIALIZED:-}" ]] || return 0
MACHINE_PLATFORM_SHELL_INITIALIZED=1
MACHINE_PACKAGE_PREFIX="$HOME/homebrew"
export PATH="$HOME/bin:$PATH:$HOME/bin"
SH

cat > "$bin/fzf" <<'SH'
#!/bin/sh
echo 'MACHINE_TEST_FZF=1'
if [ "$1" = --zsh ]; then
  echo 'zle -N fzf-completion; bindkey "^I" fzf-completion'
fi
SH
cat > "$bin/atuin" <<'SH'
#!/bin/sh
echo 'MACHINE_TEST_ATUIN=1'
SH
cat > "$bin/zoxide" <<'SH'
#!/bin/sh
echo 'MACHINE_TEST_ZOXIDE=1'
SH
chmod +x "$bin/fzf" "$bin/atuin" "$bin/zoxide"

cat > "$plugins/fzf-tab/share/fzf-tab/fzf-tab.zsh" <<'ZSH'
(( $+functions[_main_complete] )) || fail 'fzf-tab loaded before compinit'
[[ "$(bindkey "^I")" == *fzf-completion* ]] || fail 'fzf-tab loaded before fzf completion'
fzf-tab-complete() { :; }
zle -N fzf-tab-complete
bindkey "^I" fzf-tab-complete
MACHINE_TEST_FZF_TAB=1
ZSH

cat > "$plugins/zsh-syntax-highlighting/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" <<'ZSH'
[[ "$PROMPT" == *❯* ]] || fail 'highlighting loaded before prompt'
[[ "$MACHINE_TEST_FZF" == 1 && "$MACHINE_TEST_FZF_TAB" == 1 ]] || fail 'highlighting loaded before fzf and fzf-tab'
[[ "$MACHINE_TEST_ATUIN" == 1 ]] || fail 'highlighting loaded before atuin'
[[ "$MACHINE_TEST_ZOXIDE" == 1 ]] || fail 'highlighting loaded before zoxide'
typeset -gA ZSH_HIGHLIGHT_STYLES
MACHINE_TEST_SYNTAX_HIGHLIGHTING=1
ZSH

# Keep the caller's Git environment and global hooks out of the fixture.
fixture_git() {
  "${clean_env[@]}" "$test_git" -C "$test_home/repo" "$@"
}
mkdir -p "$test_home/repo" "$test_home/plain"
fixture_git init -q -b main
echo initial > "$test_home/repo/tracked"
fixture_git add tracked
fixture_git -c user.name=Test -c user.email=test@example.com commit -q -m initial
fixture_git branch upstream
fixture_git branch -q --set-upstream-to=upstream main
fixture_git init -q -b main "$test_home/empty"

cat > "$test_home/prompt.sh" <<'SH'
set -e
check_path
[[ "$MACHINE_TEST_FZF" == 1 ]] || fail 'fzf was not initialized'
[[ "$MACHINE_TEST_ZOXIDE" == 1 ]] || fail 'zoxide was not initialized'
[[ "$FZF_DEFAULT_COMMAND" == *"--exclude node_modules"* ]] || fail 'fzf includes node_modules'

expect_prompt() {
  # The hook must see the previous exit status. Bash also returns that status.
  "$prompt_hook" || true
  local rendered
  if [[ -n "$ZSH_VERSION" ]]; then
    rendered=$(print -rP -- "$PROMPT")
  else
    # Bash 3.2 lacks the prompt expansion operator.
    rendered="$PS1 $MACHINE_PROMPT_PATH$MACHINE_PROMPT_BRANCH"
  fi
  [[ "$rendered" == *"$1"* ]] || fail "expected '$1' in prompt '$rendered'"
}

test_status() {
  expect_prompt "$prompt_default"
  false || expect_prompt '[1] ❯ '
  (exit 130) || expect_prompt '[130] ❯ '
  expect_prompt "$prompt_default"
}

test_branches() {
  cd "$HOME/empty"
  [[ "$(machine_prompt_branch)" == ' main' ]] || fail 'missing unborn branch'
  cd "$HOME/repo"
  git checkout -q main
  expect_prompt ' main'
  touch new-file
  expect_prompt ' main*'
  git add new-file
  expect_prompt ' main*'
  git reset -q -- new-file
  rm new-file
  echo changed >> tracked
  expect_prompt ' main*'
  git checkout -- tracked
  rm tracked
  expect_prompt ' main*'
  git checkout -- tracked
  [[ "$(machine_prompt_branch)" == ' main' ]] || fail 'clean tracking branch marked dirty'
  echo ignored > .git/info/exclude
  touch ignored
  [[ "$(machine_prompt_branch)" == ' main' ]] || fail 'ignored file marked branch dirty'
  rm ignored
  git checkout -q -B 'topic%F{red}$branch'
  expect_prompt ' topic%F{red}$branch'
  git checkout -q --detach
  expect_prompt " $(git rev-parse --short HEAD)"
  touch untracked
  expect_prompt " $(git rev-parse --short HEAD)*"
  rm untracked
  cd "$HOME/plain"
  "$prompt_hook"
  [[ -z "${psvar[1]}$MACHINE_PROMPT_BRANCH" ]] || fail 'branch remained outside repository'
}

test_ssh() {
  SSH_CONNECTION='127.0.0.1 1000 127.0.0.1 22'
  expect_prompt "$prompt_ssh"
  unset SSH_CONNECTION
  "$prompt_hook"
  [[ "$PROMPT" != *'%n@%m'* && "$PS1" != *'\u@\h'* ]] || fail 'SSH prefix remained on local prompt'
}

test_paths() {
  cd "$HOME"
  expect_prompt '~'
  mkdir -p "one/space dir/three"
  cd "one/space dir"
  expect_prompt '~/one/space dir'
  cd three
  expect_prompt '…/space dir/three'
  cd /
  [[ "$(machine_prompt_path)" == / ]] || fail 'incorrect filesystem root'
}

test_status
test_branches
test_ssh
test_paths
SH

cat > "$test_home/zsh-test" <<'ZSH'
source "$HOME/checks.sh"
source "$HOME/.config/shell/zsh.sh"
source "$HOME/.config/shell/zsh.sh"
(( $+functions[_main_complete] )) || fail 'completion not initialized'
zmodload -e zsh/complist || fail 'complist not loaded'
(( ${_comp_options[(Ie)globdots]} )) || fail 'completion skips dotfiles'
[[ "$(bindkey "^I")" == *fzf-tab-complete* ]] || fail 'Tab binding lost'
zstyle -s ':fzf-tab:*' fzf-flags flags && [[ "$flags" == --info=hidden ]] || fail 'incorrect fzf-tab flags'
[[ "$FZF_DEFAULT_OPTS" == *'pointer:#c48dff'* ]] || fail 'fzf pointer color missing'
[[ "$FZF_CTRL_T_OPTS" == *'bat --color=always'* ]] || fail 'bat preview missing'
[[ "$_ZO_DOCTOR" == 0 ]] || fail 'zoxide doctor enabled'
[[ "$MACHINE_TEST_SYNTAX_HIGHLIGHTING" == 1 ]] || fail 'highlighting not loaded'
[[ "${ZSH_HIGHLIGHT_STYLES[unknown-token]}" == fg=white ]] || fail 'unknown token color changed'
[[ "${ZSH_HIGHLIGHT_STYLES[command]}" == fg=green ]] || fail 'command color changed'
[[ ${(M)#precmd_functions:#machine_prompt_zsh} == 1 ]] || fail 'expected exactly one prompt hook'
prompt_hook=machine_prompt_zsh
prompt_default=$'\e[39m ❯ '
prompt_ssh="$(id -un)@"
source "$HOME/prompt.sh"
ZSH

cat > "$test_home/bash-test" <<'BASH'
source "$HOME/checks.sh"
PROMPT_COMMAND="MACHINE_TEST_EXISTING_HOOK=1"
source "$HOME/.config/shell/bash.sh"
source "$HOME/.config/shell/bash.sh"
[[ "$PS1" == *❯* ]] || fail 'missing Bash prompt'
[[ "$PROMPT_COMMAND" == 'machine_prompt_bash; MACHINE_TEST_EXISTING_HOOK=1' ]] || fail 'incorrect prompt hook order'
eval "$PROMPT_COMMAND"
[[ "$MACHINE_TEST_EXISTING_HOOK" == 1 ]] || fail 'existing prompt hook did not run'
prompt_hook=machine_prompt_bash
prompt_default='\[\e[0m\] ❯ '
prompt_ssh='\u@\h'
source "$HOME/prompt.sh"
BASH

shell_env=(env -i HOME="$test_home" USER=test LOGNAME=test LC_ALL=C.UTF-8 TERM=xterm-256color
  PATH="${test_git%/*}:/usr/bin:/bin:/usr/sbin:/sbin")
"${shell_env[@]}" SHELL=/bin/zsh zsh -dfi -c 'source "$HOME/zsh-test"' </dev/null
# Interactive Bash warns about job control without a terminal. Show its log on failure.
if ! "${shell_env[@]}" SHELL="$BASH" "$BASH" --noprofile --norc -i -c 'source "$HOME/bash-test"' \
    </dev/null 2>"$test_home/bash.log"; then
  cat "$test_home/bash.log" >&2
  exit 1
fi

printf 'shell-startup.test: passed\n'
