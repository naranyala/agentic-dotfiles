#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Network Info - Display network information
# Usage: netinfo
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# Colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly CYAN='\033[0;36m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'

print_header() {
    echo -e "\n${CYAN}$1${NC}"
    echo -e "${CYAN}$(printf '─%.0s' {1..50})${NC}"
}

print_item() {
    printf "  ${YELLOW}%-12s${NC} %s\n" "$1:" "$2"
}

main() {
    echo ""
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║               Network Information                    ║"
    echo "╚══════════════════════════════════════════════════════╝"

    # ───────────────────────────────────────────────────────
    # External IP
    # ───────────────────────────────────────────────────────

    print_header "External IP"

    if command -v curl &>/dev/null; then
        local ext_ip
        ext_ip=$(curl -s --max-time 5 https://api.ipify.org 2>/dev/null || echo "Unable to determine")
        print_item "Public IP" "$ext_ip"
    fi

    # ───────────────────────────────────────────────────────
    # Hostname
    # ───────────────────────────────────────────────────────

    print_header "Host Information"

    print_item "Hostname" "$(hostname)"
    
    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        print_item "OS" "$PRETTY_NAME"
    fi

    # ───────────────────────────────────────────────────────
    # Network Interfaces
    # ───────────────────────────────────────────────────────

    print_header "Network Interfaces"

    if command -v ip &>/dev/null; then
        while IFS= read -r iface; do
            local name
            name=$(echo "$iface" | awk '{print $2}' | tr -d ':')
            
            # Skip loopback
            [[ "$name" == "lo" ]] && continue
            
            # Get IP address
            local ip_addr
            ip_addr=$(ip -4 addr show "$name" 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | head -1)
            
            # Get status
            local status
            if echo "$iface" | grep -q "state UP"; then
                status="${GREEN}UP${NC}"
            elif echo "$iface" | grep -q "state DOWN"; then
                status="${RED}DOWN${NC}"
            else
                status="UNKNOWN"
            fi
            
            # Get MAC address
            local mac
            mac=$(ip link show "$name" 2>/dev/null | grep -oP '(?<=link/ether\s)[0-9a-f:]+' | head -1)
            
            echo ""
            print_item "Interface" "$name"
            print_item "Status" "$status"
            [[ -n "$ip_addr" ]] && print_item "IP Address" "$ip_addr"
            [[ -n "$mac" ]] && print_item "MAC Address" "$mac"
            
        done < <(ip -br link show 2>/dev/null)
    fi

    # ───────────────────────────────────────────────────────
    # DNS
    # ───────────────────────────────────────────────────────

    print_header "DNS Configuration"

    if [[ -f /etc/resolv.conf ]]; then
        local dns_servers
        dns_servers=$(grep "^nameserver" /etc/resolv.conf | awk '{print $2}' | tr '\n' ' ')
        print_item "DNS Servers" "$dns_servers"
    fi

    # ───────────────────────────────────────────────────────
    # Gateway
    # ───────────────────────────────────────────────────────

    print_header "Gateway"

    if command -v ip &>/dev/null; then
        local gateway
        gateway=$(ip route | grep default | awk '{print $3}' | head -1)
        [[ -n "$gateway" ]] && print_item "Default Gateway" "$gateway"
    fi

    # ───────────────────────────────────────────────────────
    # Connection Test
    # ───────────────────────────────────────────────────────

    print_header "Connection Test"

    local hosts=("8.8.8.8" "1.1.1.1" "google.com")
    local connected=false
    
    for host in "${hosts[@]}"; do
        if ping -c 1 -W 2 "$host" &>/dev/null; then
            connected=true
            print_item "$host" "${GREEN}Reachable${NC}"
            break
        fi
    done
    
    if ! $connected; then
        print_item "Internet" "${RED}Not reachable${NC}"
    fi

    # ───────────────────────────────────────────────────────
    # Network Manager Status
    # ───────────────────────────────────────────────────────

    print_header "Network Manager"

    if command -v nmcli &>/dev/null; then
        local nm_status
        nm_status=$(nmcli -t -f RUNNING general 2>/dev/null | head -1)
        
        if [[ "$nm_status" == "running" ]]; then
            print_item "Status" "${GREEN}Running${NC}"
            
            # Get connection info
            local connection
            connection=$(nmcli -t -f NAME,TYPE connection show --active 2>/dev/null | head -3)
            if [[ -n "$connection" ]]; then
                echo ""
                echo "  Active connections:"
                while IFS=: read -r name type; do
                    echo "    • $name ($type)"
                done <<< "$connection"
            fi
        else
            print_item "Status" "${YELLOW}Not running${NC}"
        fi
    else
        print_item "Status" "nmcli not available"
    fi

    # ───────────────────────────────────────────────────────
    # Listening Ports
    # ───────────────────────────────────────────────────────

    print_header "Listening Ports"

    if command -v ss &>/dev/null; then
        local ports
        ports=$(ss -tuln 2>/dev/null | grep LISTEN | head -5)
        
        if [[ -n "$ports" ]]; then
            echo "$ports" | while read -r proto recv send local remote; do
                local port
                port=$(echo "$local" | rev | cut -d: -f1 | rev)
                local addr
                addr=$(echo "$local" | rev | cut -d: -f2- | rev)
                echo "  $proto $addr:$port"
            done
        else
            echo "  No listening ports found"
        fi
    fi

    echo ""
}

main "$@"
