#!/usr/bin/env bash
# Create a new employee account in the isolated Linux lab.
set -euo pipefail

usage() {
    printf 'Usage: %s lab-username {it|engineering|finance}\n' "$0" >&2
    exit 1
}

[[ $# -eq 2 ]] || usage
username=$1
department=$2

# Restrict this utility to lab accounts and approved departments.
[[ $username =~ ^lab-[a-z][a-z0-9-]{0,19}$ ]] || usage
case "$department" in
    it|engineering|finance) group="lab-$department" ;;
    *) usage ;;
esac

if (( EUID != 0 )); then
    echo 'Error: run with sudo in a disposable lab VM.' >&2
    exit 1
fi
if ! getent group "$group" >/dev/null; then
    echo "Error: department group $group does not exist." >&2
    exit 1
fi
if getent passwd "$username" >/dev/null || getent group "$username" >/dev/null ||
   [[ -e /home/$username || -L /home/$username ]]; then
    echo "Error: account, private group or home already exists for $username." >&2
    exit 1
fi

# Create a private primary group and a supplementary department group.
useradd -m -U -d "/home/$username" -s /bin/bash -G "$group" "$username"

# Keep personal files private; require interactive password setup later.
chmod 0700 "/home/$username"
chage -m 1 -M 90 -W 14 "$username"

printf 'Created %s in %s.\n' "$username" "$group"
id "$username"
printf 'Password login is initially locked. To activate, run: sudo passwd %s\n' "$username"
printf 'Then require a password change at first login: sudo chage -d 0 %s\n' "$username"
