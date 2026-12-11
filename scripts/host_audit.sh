#!/usr/bin/env bash
# Collects host CPU, memory, disk, and service vitals into a structured log for monitoring.

set -euo pipefail

DISK_THRESHOLD=85
MEM_THRESHOLD=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LOG_DIR="$SCRIPT_DIR/../logs"
mkdir -p "$LOG_DIR"
LOG_DIR="$(cd "$LOG_DIR" && pwd)"
LOG_FILE="$LOG_DIR/host_vitals.log"




get_cpu_load(){
   awk '{print $1}' /proc/loadavg
}

# get_cpu_load

get_memory_usage(){
    free -m | awk '/^Mem:/ {printf "%.0f",($3 / $2) * 100}'
}
# get_memory_usage

get_disk_usage(){
    df -P / | awk 'NR==2 {print $5}'  | tr -d '%'
} 
# get_disk_usage

check_service_status() {
    local service_name="$1"
    systemctl is-active "$service_name" 2>/dev/null || true
      
}

timestamp="$(date -Iseconds)"
cpu_load="$(get_cpu_load)"
mem_pct="$(get_memory_usage)"
disk_pct="$(get_disk_usage)"
nginx_status="$(check_service_status nginx)"
mysql_status="$(check_service_status mysql)"

echo "${timestamp} cpu_load = ${cpu_load} mem_pct = ${mem_pct} disk_pct = ${disk_pct} nginx = ${nginx_status} mysql = ${mysql_status}" >> "$LOG_FILE"

evaluate_alerts(){
local mem_pct="$1"
local disk_pct="$2"
local nginx_status="$3"
local mysql_status="$4"
local timestamp
timestamp="$(date -Iseconds)"

if (( mem_pct > MEM_THRESHOLD )); then
    echo "${timestamp} [ALERT] High memeory usage: ${mem_pct}% (threshold: ${MEM_THRESHOLD}%)" >> "$LOG_FILE"
fi


if (( disk_pct > DISK_THRESHOLD )); then
    echo "${timestamp} [ALERT] High disk space usage: ${disk_pct}% (threshold: ${DISK_THRESHOLD}%)" >> "$LOG_FILE"
fi

if [[ $nginx_status != "active" ]]; then
    echo "${timestamp} [ALERT] Service nginx is ${nginx_status}" >>"$LOG_FILE"
fi

if [[ $mysql_status != "active" ]]; then
    echo "${timestamp} [ALERT] Service mysql is ${mysql_status}" >> "$LOG_FILE"
fi

}

evaluate_alerts "$mem_pct" "$disk_pct" "$nginx_status" "$mysql_status"
