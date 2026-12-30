#!/usr/bin/env bash

# network_traffic.sh [-tPOLLING_INTERVAL] [NETWORK_INTERFACE...]
# By default, count hardware-backed interfaces (including USB and VM NICs),
# not VPNs, bridges or other virtual overlays. Explicit names override this.

isecs=1
: "${rate_max:=1000000}" # bytes/s at 100%; can be overridden via environment

# `snore` adapted from https://blog.dhampir.no/content/sleeping-without-a-subprocess-in-bash-and-how-to-sleep-forever
snore() {
    local IFS
    [[ -n "${_snore_fd:-}" ]] || { exec {_snore_fd}<> <(:); } 2>/dev/null
    read -r -t "$1" -u "$_snore_fd" || :
}

# Keep the original compact, decimal B/K/M/G/T/P display.
human_readable() {
    local value=$1 digits unit length
    local hrunits=(B K M G T P E)
    digits=${#value}
    unit=$(((digits - 1) / 3))
    length=$((digits - unit * 3))
    printf -v "$2" '%s%s' "${value:0:length}" "${hrunits[unit]}"
}

json_escape() {
    local value=$1
    value=${value//\\/\\\\}
    value=${value//\"/\\\"}
    value=${value//$'\n'/\\n}
    value=${value//$'\r'/\\r}
    value=${value//$'\t'/\\t}
    printf -v "$2" '%s' "$value"
}

exit_err() {
    local text_json tooltip_json
    json_escape "$1" text_json
    json_escape "$2" tooltip_json
    printf '{"text": "⚠ %s", "tooltip": "%s", "class": "error"}\n' "$text_json" "$tooltip_json"
    exit "${3:-1}"
}

while getopts ':t:' opt; do
    case "$opt" in
    t) isecs=$OPTARG ;;
    *) exit_err 'Invalid option' 'Usage: network_traffic.sh [-tPOLLING_INTERVAL] [NETWORK_INTERFACE...]' 2 ;;
    esac
done
shift "$((OPTIND - 1))"

[[ $isecs =~ ^[1-9][0-9]{0,8}$ ]] || exit_err 'Invalid interval' 'Polling interval must be a positive integer (seconds)' 2
[[ $rate_max =~ ^[1-9][0-9]{0,14}$ ]] || exit_err 'Invalid rate_max' 'rate_max must be a positive integer (bytes/s)' 2

# Exact names, including names containing dots or hyphens. An explicitly
# requested interface may be absent at startup and appear later (hot-plug).
declare -A requested=() prev_rx=() prev_tx=() prev_index=() seen=()
for iface in "$@"; do
    [[ -n $iface && $iface != *[[:space:]/:]* ]] || exit_err 'Invalid interface' 'Invalid network interface name' 2
    requested["$iface"]=1
done

# /proc/uptime supplies a monotonic clock with centisecond resolution.
# Using elapsed time avoids assuming every polling cycle takes exactly isecs.
prev_time=0
while :; do
    if ! read -r uptime _ </proc/uptime; then
        exit_err 'Clock unavailable' 'Cannot read /proc/uptime'
    fi
    now=$((10#${uptime/./}))
    elapsed=$((now - prev_time))
    total_rx=0 total_tx=0 tooltip=''
    seen=()

    # Discover interfaces again on every sample, not only on startup.
    # /proc/net/dev contains cumulative RX bytes (field 1) and TX bytes (field 9).
    if ! readarray -t -s 2 proc_net_dev </proc/net/dev; then
        exit_err 'Network unavailable' 'Cannot read /proc/net/dev'
    fi
    for row in "${proc_net_dev[@]}"; do
        IFS=: read -r iface counters <<<"$row"
        iface=${iface//[[:space:]]/}
        [[ -n $iface ]] || continue
        sys="/sys/class/net/$iface"

        if ((${#requested[@]})); then
            [[ ${requested[$iface]+yes} ]] || continue
        else
            # Count the underlying link once, not both a VPN/bridge and its NIC.
            [[ $iface != lo && -e $sys/device ]] || continue
        fi

        # Skip an interface that disappeared during the sample. ifindex also
        # distinguishes a newly recreated interface with the same name.
        read -r index 2>/dev/null <"$sys/ifindex" || continue
        read -r -a data <<<"$counters"
        rx=${data[0]:-} tx=${data[8]:-}
        [[ $rx =~ ^[0-9]+$ && $tx =~ ^[0-9]+$ ]] || continue
        seen["$iface"]=1
        rx_rate=0 tx_rate=0

        # Establish a baseline on startup/hot-plug; ignore counter resets.
        if [[ ${prev_index[$iface]-} == "$index" ]] && ((elapsed > 0)); then
            if ((rx >= prev_rx[$iface])); then
                rx_rate=$(((rx - prev_rx[$iface]) * 100 / elapsed))
            fi
            if ((tx >= prev_tx[$iface])); then
                tx_rate=$(((tx - prev_tx[$iface]) * 100 / elapsed))
            fi
        fi
        prev_rx["$iface"]=$rx
        prev_tx["$iface"]=$tx
        prev_index["$iface"]=$index
        ((total_rx += rx_rate, total_tx += tx_rate))

        human_readable "$rx_rate" hr_rx
        human_readable "$tx_rate" hr_tx
        # Escape Pango markup in interface names before JSON encoding.
        label=${iface//&/'&amp;'}
        label=${label//</'&lt;'}
        label=${label//>/'&gt;'}
        printf -v line '%s: %4s⇣ %4s⇡' "$label" "$hr_rx" "$hr_tx"
        tooltip+="${tooltip:+$'\n'}$line"
    done

    # Forget removed interfaces so replugging cannot reuse stale counters.
    for iface in "${!prev_index[@]}"; do
        if [[ ! ${seen[$iface]+yes} ]]; then
            unset 'prev_rx[$iface]' 'prev_tx[$iface]' 'prev_index[$iface]'
        fi
    done
    prev_time=$now

    human_readable "$total_rx" hr_rx
    human_readable "$total_tx" hr_tx
    json_escape "${tooltip:-No monitored network interfaces}" tooltip_json
    percentage=$(((total_rx + total_tx) * 100 / rate_max))
    ((percentage <= 100)) || percentage=100

    printf '{"text": "%4s⇣ %4s⇡", "tooltip": "%s", "percentage": %d}\n' \
        "$hr_rx" "$hr_tx" "$tooltip_json" "$percentage"
    snore "$isecs"
done

# Waybar custom module: do NOT use "interval" (continuous JSON output).
# "custom/network_traffic": {
#   "exec": "~/.config/waybar/scripts/network_traffic.sh",
#   "return-type": "json"
# },
