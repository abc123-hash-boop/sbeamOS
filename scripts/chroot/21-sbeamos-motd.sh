#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[INFO] %s\n' "$*"; }

log "Configuring the SbeamOS dynamic login banner..."
install -d -m 0755 /etc/update-motd.d
cat > /etc/update-motd.d/10-sbeamos <<'MOTD_EOF'
#!/usr/bin/env bash
set -u

[[ -n "${TERM:-}" && "${TERM:-dumb}" != "dumb" ]] && COLOR=1 || COLOR=0
if (( COLOR )); then
  BLUE=$'\033[38;5;75m'; CYAN=$'\033[38;5;81m'; WHITE=$'\033[1;37m'
  MUTED=$'\033[38;5;245m'; GREEN=$'\033[38;5;114m'; RESET=$'\033[0m'
else
  BLUE=''; CYAN=''; WHITE=''; MUTED=''; GREEN=''; RESET=''
fi

source /etc/os-release 2>/dev/null || true
OS_NAME=${PRETTY_NAME:-SbeamOS}
HOST_NAME=$(hostname 2>/dev/null || printf unknown)
KERNEL=$(uname -r 2>/dev/null || printf unknown)
UPTIME=$(uptime -p 2>/dev/null | sed 's/^up //' || printf unknown)
CPU=$(awk -F': ' '/model name/ {print $2; exit}' /proc/cpuinfo 2>/dev/null)
[[ -n "$CPU" ]] || CPU=$(uname -m)
MEMORY=$(awk '/MemTotal:/ {t=$2} /MemAvailable:/ {a=$2} END {if (t>0) printf "%.1f GiB / %.1f GiB", (t-a)/1048576, t/1048576; else print "unknown"}' /proc/meminfo 2>/dev/null)
ROOT_DISK=$(df -hP / 2>/dev/null | awk 'NR==2 {printf "%s used of %s (%s)", $3, $2, $5}')
IP_ADDR=$(ip -o -4 addr show scope global 2>/dev/null | awk '!/inet 127\./ {sub(/\/.*/, "", $4); printf "%s%s", sep, $4; sep="  "}')
[[ -n "$IP_ADDR" ]] || IP_ADDR='No IPv4 address'
LOAD=$(cut -d' ' -f1-3 /proc/loadavg 2>/dev/null || printf unknown)

printf '\n'
printf '%s  ____  %s\n' "$BLUE" "$RESET"
printf '%s / ___| %s  %sSbeamOS%s\n' "$BLUE" "$RESET" "$WHITE" "$RESET"
printf '%s| |  _  %s  %sA familiar desktop. A capable system.%s\n' "$BLUE" "$RESET" "$MUTED" "$RESET"
printf '%s| |_| | %s\n' "$BLUE" "$RESET"
printf '%s \____| %s  %s%s%s\n' "$BLUE" "$RESET" "$CYAN" "$OS_NAME" "$RESET"
printf '\n'
printf '  %s%-12s%s %s\n' "$MUTED" 'Host' "$RESET" "$HOST_NAME"
printf '  %s%-12s%s %s\n' "$MUTED" 'Kernel' "$RESET" "$KERNEL"
printf '  %s%-12s%s %s\n' "$MUTED" 'Uptime' "$RESET" "$UPTIME"
printf '  %s%-12s%s %s\n' "$MUTED" 'CPU' "$RESET" "$CPU"
printf '  %s%-12s%s %s\n' "$MUTED" 'Memory' "$RESET" "$MEMORY"
printf '  %s%-12s%s %s\n' "$MUTED" 'Storage' "$RESET" "${ROOT_DISK:-unknown}"
printf '  %s%-12s%s %s\n' "$MUTED" 'IPv4' "$RESET" "$IP_ADDR"
printf '  %s%-12s%s %s\n' "$MUTED" 'Load' "$RESET" "$LOAD"
printf '\n'
printf '  %sManage your system with confidence.%s\n' "$GREEN" "$RESET"
printf '  %sDocumentation: https://github.com/abc123-hash-boop/sbeamOS%s\n' "$MUTED" "$RESET"
printf '\n'
MOTD_EOF
chmod 0755 /etc/update-motd.d/10-sbeamos

: > /etc/motd

log "SbeamOS dynamic login banner configured."
