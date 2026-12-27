#!/usr/bin/env bash
set -ex
START_COMMAND="/opt/bambu-studio/launcher.sh"
# The process renames itself, so match on the full path
PGREP="squashfs-root/bin/bambu-studio"
export MAXIMIZE="true"
export MAXIMIZE_NAME="Untitled"
MAXIMIZE_SCRIPT=$STARTUPDIR/maximize_window.sh
DEFAULT_ARGS=""
ARGS=${APP_ARGS:-$DEFAULT_ARGS}

FORCE=$2

kasm_startup() {
    if [ -z "$DISABLE_CUSTOM_STARTUP" ] || [ -n "$FORCE" ] ; then
        echo "Entering process startup loop"
        set +x
        while true
        do
            if ! pgrep -f $PGREP > /dev/null
            then
                /usr/bin/filter_ready
                /usr/bin/desktop_ready
                set +e
                bash ${MAXIMIZE_SCRIPT} &
                $START_COMMAND $ARGS
                set -e
            fi
            sleep 1
        done
        set -x
    fi
}

kasm_startup
