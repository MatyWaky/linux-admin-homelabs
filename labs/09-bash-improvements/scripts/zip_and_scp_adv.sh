#!/bin/bash

SERVERS=(
	192.168.1.191
	192.168.1.193
	192.168.1.195
)

REMOTE_USER="user"
REMOTE_DIR="/home/$REMOTE_USER"
LOCAL_DIR="."

failed=0

handle_result() {
    local server="$1"
    local result="$2"

    case "$result" in
        0)   return 0 ;;
        10)  echo "[$server] ERROR: Remote directory not accessible." ;;
        11)  echo "[$server] INFO: No TXT files found - skipping." ;;
        12)  echo "[$server] ERROR: ZIP creation failed." ;;
        13)  echo "[$server] ERROR: ZIP verification failed." ;;
        127) echo "[$server] ERROR: Required command not found." ;;
        255) echo "[$server] ERROR: SSH connection/authentication failed." ;;
        *)   echo "[$server] ERROR: Unexpected exit code ($result)." ;;
    esac

    failed=1
    return 1
}

for server in "${SERVERS[@]}"; do
	echo -e "\n[$server] Start..."

	archive=$(ssh "$REMOTE_USER@$server" bash -s -- "$REMOTE_DIR" << 'REMOTE'
cd "$1" || exit 10
compgen -G '*.txt' > /dev/null || exit 11

archive="$(hostname)_$(date +%F).zip"

zip -q "$archive" ./*.txt || exit 12
unzip -tq "$archive" > /dev/null || exit 13

printf "%s" "$archive"
REMOTE
)
	result=$?

	handle_result "$server" "$result" || continue

	if scp -q "$REMOTE_USER@$server:$REMOTE_DIR/$archive" "$LOCAL_DIR/"; then
		echo "[$server] Downloaded $archive."
	else
		echo "[$server] SCP error."
		failed=1
	fi
done

exit "$failed"
