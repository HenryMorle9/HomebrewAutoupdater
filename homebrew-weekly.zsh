#!/bin/zsh

set -u

timestamp() {
  date '+%Y-%m-%d %H:%M:%S'
}

log() {
  printf '[%s] %s\n' "$(timestamp)" "$1"
}

run_step() {
  local description="$1"
  shift

  log "Starting: ${description}"
  "$@"
  local exit_code=$?

  if [[ $exit_code -eq 0 ]]; then
    log "Finished: ${description}"
  else
    log "Failed: ${description} (exit ${exit_code})"
  fi

  return $exit_code
}

main() {
  export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

  local brew_bin
  brew_bin="$(command -v brew || true)"

  if [[ -z "${brew_bin}" ]]; then
    log "Homebrew was not found in PATH."
    exit 127
  fi

  local cellar_path
  cellar_path="$("${brew_bin}" --cellar 2>/dev/null || true)"

  if [[ -n "${cellar_path}" && ! -w "${cellar_path}" ]]; then
    log "Warning: ${cellar_path} is not writable by $(id -un). brew upgrade may fail until permissions are fixed."
  fi

  log "Weekly Homebrew maintenance started."

  local failed=0

  run_step "brew update" "${brew_bin}" update || failed=1
  run_step "brew upgrade" "${brew_bin}" upgrade || failed=1
  run_step "brew cleanup" "${brew_bin}" cleanup || failed=1

  if [[ $failed -eq 0 ]]; then
    log "Weekly Homebrew maintenance completed successfully."
  else
    log "Weekly Homebrew maintenance completed with errors."
  fi

  exit $failed
}

main "$@"
