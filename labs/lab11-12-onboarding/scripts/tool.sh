#!/usr/bin/env bash
set -euo pipefail
trap 'echo "tool.sh: error on line $LINENO" >&2' ERR

usage() {
  echo "usage: $(basename "$0") [disk|users|check <user>|newuser <user>]" >&2
}

valid_user() { [[ "$1" =~ ^[a-z][a-z0-9]{2,15}$ ]]; }
show_disk()  { df -h; }
show_users() { who; }

check_user() {
  local user="${1:-}"
  [[ -z "$user" ]] && { echo "tool.sh: give a user name, for example: tool.sh check dabenova" >&2; exit 2; }
  valid_user "$user" || { echo "tool.sh: user name must be 3-16 lowercase letters or digits, got '$user'" >&2; exit 2; }
  id "$user"
}

new_user() {
  local user="${1:-}"
  [[ -z "$user" ]] && { echo "tool.sh: give a user name, for example: tool.sh newuser dabenova" >&2; exit 2; }
  valid_user "$user" || { echo "tool.sh: user name must be 3-16 lowercase letters or digits, got '$user'" >&2; exit 2; }
  [[ $EUID -eq 0 ]] || { echo "tool.sh: must be run as root (use sudo)" >&2; exit 2; }
  if id "$user" &>/dev/null; then
    echo "tool.sh: account '$user' already exists - nothing changed." >&2
    exit 3
  fi
  getent group staff >/dev/null || groupadd staff
  useradd -m -s /bin/bash -G staff "$user"
  chmod 750 "/home/$user"
  passwd "$user"
  chage -d 0 "$user"
}

if [[ $# -eq 0 ]]; then
  echo "1) disk  2) users  3) check  4) newuser  q) quit"
  read -rp "Choose: " c
  case "$c" in
    1) show_disk ;;
    2) show_users ;;
    3) read -rp "User: " u; check_user "$u" ;;
    4) read -rp "User: " u; new_user "$u" ;;
    *) usage; exit 2 ;;
  esac
  exit 0
fi

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  disk)    show_disk ;;
  users)   show_users ;;
  check)   check_user "${2:-}" ;;
  newuser) new_user "${2:-}" ;;
  *) echo "tool.sh: '$1' is not an entry. Use disk, users, check or newuser." >&2; exit 2 ;;
esac
