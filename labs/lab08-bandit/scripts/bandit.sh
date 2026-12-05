[04.12.2026 23:56] Aimaral: shellcheck scripts/bandit.sh > evidence/shellcheck-clean.txt 2>&1; echo "exit code: $?" >> evidence/shellcheck-clean.txt

[05.12.2026 00:08] Aimaral: #!/bin/bash



if [ "$#" -ne 1 ]; then

    echo "usage: ./scripts/bandit.sh <level>" >&2

    exit 1

fi



if ! [[ "$1" =~ ^[0-9]+$ ]]; then

    echo "error: level must be a number, got '$1'" >&2

    exit 1

fi



ssh bandit"$1"@bandit.labs.overthewire.org -p 2220

