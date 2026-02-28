#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Process Monitor - Quick process and resource monitoring
# Usage: procmon [option]
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# Colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly RED='\033[0;31m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

usage() {
    cat << EOF
Process and resource monitoring

Usage: $0 [option]

Options:
    top         Show top processes by CPU
    mem         Show top processes by memory
    tree        Show process tree
    search      Search for process by name
    kill        Interactive process killer
    help        Show this help

Examples:
    $0 top          # Top CPU consumers
    $0 mem          # Top memory consumers
    $0 search nvim  # Search for nvim processes
EOF
}

show_top_cpu() {
    echo -e "${CYAN}Top 15 Processes by CPU${NC}"
    echo ""
    printf "  %-8s %-8s %-6s %-30s %s\n" "PID" "USER" "CPU%" "COMMAND" "TIME"
    echo "  ──────────────────────────────────────────────────────────────"
    
    ps -eo pid,user,%cpu,comm,time --sort=-%cpu | head -16 | tail -15 | \
    while read -r pid user cpu comm time; do
        if (( $(echo "$cpu > 5" | bc -l 2>/dev/null || echo 0) )); then
            printf "  ${RED}%-8s${NC} %-8s %-6s %-30s %s\n" "$pid" "$user" "$cpu" "$comm" "$time"
        else
            printf "  %-8s %-8s %-6s %-30s %s\n" "$pid" "$user" "$cpu" "$comm" "$time"
        fi
    done
    echo ""
}

show_top_mem() {
    echo -e "${CYAN}Top 15 Processes by Memory${NC}"
    echo ""
    printf "  %-8s %-8s %-6s %-30s %s\n" "PID" "USER" "MEM%" "COMMAND" "RSS"
    echo "  ──────────────────────────────────────────────────────────────"
    
    ps -eo pid,user,%mem,comm,rss --sort=-%mem | head -16 | tail -15 | \
    while read -r pid user mem comm rss; do
        local rss_mb=$((rss / 1024))
        if (( $(echo "$mem > 5" | bc -l 2>/dev/null || echo 0) )); then
            printf "  ${RED}%-8s${NC} %-8s %-6s %-30s %sMB\n" "$pid" "$user" "$mem" "$comm" "$rss_mb"
        else
            printf "  %-8s %-8s %-6s %-30s %sMB\n" "$pid" "$user" "$mem" "$comm" "$rss_mb"
        fi
    done
    echo ""
}

show_process_tree() {
    echo -e "${CYAN}Process Tree${NC}"
    echo ""
    
    if command -v pstree &>/dev/null; then
        pstree -pah 2>/dev/null | head -50
    elif command -v ps &>/dev/null; then
        ps -ef --forest | head -50
    else
        echo "Neither pstree nor ps available"
    fi
    echo ""
}

search_process() {
    local search="$1"
    
    if [[ -z "$search" ]]; then
        echo "Usage: $0 search <pattern>"
        exit 1
    fi
    
    echo -e "${CYAN}Processes matching: $search${NC}"
    echo ""
    
    local results
    results=$(ps -ef | grep -i "$search" | grep -v grep)
    
    if [[ -z "$results" ]]; then
        echo "  No processes found"
        return 0
    fi
    
    printf "  %-8s %-8s %-6s %s\n" "PID" "USER" "CPU%" "COMMAND"
    echo "  ────────────────────────────────────────────────────"
    
    echo "$results" | while read -r user pid ppid c stime tty time cmd; do
        printf "  %-8s %-8s %-6s %s\n" "$pid" "$user" "$c" "$cmd"
    done
    echo ""
}

kill_process() {
    echo -e "${RED}Interactive Process Killer${NC}"
    echo ""
    
    read -rp "Enter process name or PID to kill: " target
    
    if [[ -z "$target" ]]; then
        echo "Cancelled"
        return 0
    fi
    
    # Find processes
    local results
    if [[ "$target" =~ ^[0-9]+$ ]]; then
        # Target is PID
        results=$(ps -p "$target" -o pid,user,comm --no-headers 2>/dev/null)
    else
        # Target is name
        results=$(pgrep -la "$target" 2>/dev/null | head -10)
    fi
    
    if [[ -z "$results" ]]; then
        echo "No processes found"
        return 0
    fi
    
    echo ""
    echo "Found processes:"
    echo "$results"
    echo ""
    
    read -rp "Enter PID to kill (or 'q' to quit): " pid_to_kill
    
    if [[ "$pid_to_kill" == "q" ]]; then
        echo "Cancelled"
        return 0
    fi
    
    if [[ -n "$pid_to_kill" ]]; then
        read -rp "Really kill process $pid_to_kill? (y/N) " -n 1 -r
        echo
        
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            if kill "$pid_to_kill" 2>/dev/null; then
                echo -e "${GREEN}✓ Process $pid_to_kill killed${NC}"
            else
                echo -e "${RED}✗ Failed to kill process${NC}"
            fi
        fi
    fi
}

show_resource_summary() {
    echo -e "${CYAN}Resource Summary${NC}"
    echo ""
    
    # CPU
    local cpu_load
    cpu_load=$(uptime | awk -F'load average:' '{print $2}' | xargs)
    echo -e "  ${YELLOW}CPU Load:${NC} $cpu_load"
    
    # Memory
    if command -v free &>/dev/null; then
        local mem_info
        mem_info=$(free -h | awk '/^Mem:/ {printf "%s / %s (%.0f%% used)", $3, $2, $3*100/$2}')
        echo -e "  ${YELLOW}Memory:${NC} $mem_info"
    fi
    
    # Disk
    if command -v df &>/dev/null; then
        local disk_info
        disk_info=$(df -h / | awk 'NR==2 {printf "%s / %s (%s used)", $3, $2, $5}')
        echo -e "  ${YELLOW}Disk:${NC} $disk_info"
    fi
    
    echo ""
}

main() {
    local command="${1:-summary}"
    
    case "$command" in
        top)
            show_resource_summary
            show_top_cpu
            ;;
        mem)
            show_resource_summary
            show_top_mem
            ;;
        tree)
            show_process_tree
            ;;
        search)
            search_process "${2:-}"
            ;;
        kill)
            kill_process
            ;;
        summary)
            show_resource_summary
            ;;
        help|--help|-h)
            usage
            ;;
        *)
            echo "Unknown command: $command"
            usage
            exit 1
            ;;
    esac
}

main "$@"
