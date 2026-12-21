# claude: opens claude-launch (~/code/claude-launch, home/claude-launch.nix), the home screen with
# the accounts' usage and conversations, then does what was picked there. Sourced from ~/.zshrc.
# A function, not a script, so a resumed conversation's `cd` stays after claude exits.
#
#   claude               home screen → resume a conversation (cd's to its folder) or start one here
#   claude <args>        account tabs only → `claude <args>` with that account
#   claude_personal      home screen opened on that account; claude_work likewise
#   claude_personal <args>   straight to `claude <args>` with that account
#   no terminal          (scripts, pipes) runs the real claude as is
#
# Accounts: personal = ~/.claude-personal, work = ~/.claude (CLAUDE_CONFIG_DIR unset).

# Older versions of this setup made these aliases; a shell that still has them would expand
# them inside the definitions below (parse error on `source ~/.zshrc`) and run them instead.
unalias claude claude_personal claude_work 2>/dev/null

# Runs the real claude with the account's config dir, without touching the shell's own env.
function _claude_run {
  local account=$1; shift
  if [[ $account == personal ]]; then
    CLAUDE_CONFIG_DIR=$HOME/.claude-personal command claude "$@"
  else
    env -u CLAUDE_CONFIG_DIR claude "$@"   # env runs the binary, not this function
  fi
}

# Shows the home screen and acts on its one line of output (tab-separated):
#   new <account> <dir> | resume <account> <dir> <id> | account <account>
# Quitting prints nothing: then nothing happens and the cwd stays.
function _claude_home {
  local out kind account dir id
  out=$(command claude-launch "$@") || return 0
  IFS=$'\t' read -r kind account dir id <<< "$out"
  case $kind in
    new)     _claude_run $account ;;
    resume)  cd -- $dir && _claude_run $account --resume $id ;;
    account) _claude_run $account "${_claude_args[@]}" ;;
  esac
}

function claude {
  if [[ ! -t 0 || ! -t 1 ]] || (( ! $+commands[claude-launch] )); then
    command claude "$@"
    return
  fi
  if (( $# )); then
    local -a _claude_args=("$@")
    _claude_home --accounts-only
  else
    _claude_home
  fi
}

# with arguments, or before claude-launch is installed, straight to claude
function claude_personal { if (( $# || ! $+commands[claude-launch] )); then _claude_run personal "$@"; else _claude_home --account personal; fi }
function claude_work     { if (( $# || ! $+commands[claude-launch] )); then _claude_run work "$@";     else _claude_home --account work; fi }
