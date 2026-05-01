#!/bin/zsh

set -euo pipefail

LABEL="local.homebrew.autoupdater"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLIST_TEMPLATE="${SCRIPT_DIR}/launchd/${LABEL}.plist.template"
SCRIPT_PATH="${SCRIPT_DIR}/homebrew-weekly.zsh"
PLIST_DIR="${HOME}/Library/LaunchAgents"
PLIST_PATH="${PLIST_DIR}/${LABEL}.plist"
LOG_DIR="${HOME}/Library/Logs"
OUT_LOG="${LOG_DIR}/homebrew-autoupdater.log"
ERR_LOG="${LOG_DIR}/homebrew-autoupdater.error.log"
GUI_DOMAIN="gui/$(id -u)"

mkdir -p "${PLIST_DIR}" "${LOG_DIR}"

if [[ ! -f "${PLIST_TEMPLATE}" ]]; then
  echo "Missing plist template: ${PLIST_TEMPLATE}" >&2
  exit 1
fi

if [[ ! -x "${SCRIPT_PATH}" ]]; then
  echo "Script is not executable: ${SCRIPT_PATH}" >&2
  exit 1
fi

sed \
  -e "s|__SCRIPT_PATH__|${SCRIPT_PATH}|g" \
  -e "s|__OUT_LOG__|${OUT_LOG}|g" \
  -e "s|__ERR_LOG__|${ERR_LOG}|g" \
  "${PLIST_TEMPLATE}" > "${PLIST_PATH}"

launchctl bootout "${GUI_DOMAIN}" "${PLIST_PATH}" 2>/dev/null || true
launchctl bootstrap "${GUI_DOMAIN}" "${PLIST_PATH}"
launchctl enable "${GUI_DOMAIN}/${LABEL}"

if [[ "${1:-}" == "--run-now" ]]; then
  launchctl kickstart -k "${GUI_DOMAIN}/${LABEL}"
fi

echo "Installed ${LABEL}"
echo "Plist: ${PLIST_PATH}"
echo "Stdout log: ${OUT_LOG}"
echo "Stderr log: ${ERR_LOG}"
echo "Schedule: Sunday at 03:00"
