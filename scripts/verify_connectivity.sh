#!/bin/bash
# MeYouWeDo Cluster Connectivity Verification Script
# Tests SSH connectivity and service availability on e540, mini, iMac nodes

set -euo pipefail

# Configuration - UPDATE THESE WITH ACTUAL IPS
E540_IP="[IP_ADDRESS]"  # Replace with actual IP
MINI_IP="[IP_ADDRESS]"  # Replace with actual IP
IMAC_IP="[IP_ADDRESS]"  # Replace with actual IP
SSH_USER="ai_dir"       # Default user, mini/imac may have different
SSH_PASS="90-=op[]"     # Password for all users
TIMEOUT=10

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

test_ping() {
    local ip=$1
    local name=$2
    if ping -c 2 -W 2 "$ip" >/dev/null 2>&1; then
        log "$name ($ip): ✓ Ping successful"
        return 0
    else
        error "$name ($ip): ✗ Ping failed"
        return 1
    fi
}

test_ssh() {
    local ip=$1
    local user=$2
    local name=$3
    
    # Try SSH with password using sshpass if available
    if command -v sshpass >/dev/null 2>&1; then
        if sshpass -p "$SSH_PASS" ssh -o StrictHostKeyChecking=no -o ConnectTimeout="$TIMEOUT" -o BatchMode=no "$user@$ip" "echo 'SSH test successful'" >/dev/null 2>&1; then
            log "$name ($ip): ✓ SSH connection successful"
            return 0
        else
            error "$name ($ip): ✗ SSH connection failed"
            return 1
        fi
    else
        warn "sshpass not available, trying SSH key auth (will fail if not set up)"
        if ssh -o StrictHostKeyChecking=no -o ConnectTimeout="$TIMEOUT" -o BatchMode=yes "$user@$ip" "echo 'SSH test successful'" >/dev/null 2>&1; then
            log "$name ($ip): ✓ SSH connection successful (key auth)"
            return 0
        else
            error "$name ($ip): ✗ SSH connection failed (key auth)"
            return 1
        fi
    fi
}

test_service() {
    local ip=$1
    local port=$2
    local service=$3
    local name=$4
    
    if curl -s --max-time "$TIMEOUT" "http://$ip:$port" >/dev/null 2>&1; then
        log "$name ($ip:$port): ✓ $service reachable"
        return 0
    else
        warn "$name ($ip:$port): ✗ $service not reachable"
        return 1
    fi
}

test_llama_cpp() {
    local ip=$1
    local name=$2
    
    if curl -s --max-time "$TIMEOUT" "http://$ip:8080/api/tags" >/dev/null 2>&1; then
        log "$name ($ip:8080): ✓ llama.cpp API reachable"
        # Try to get actual models
        local models=$(curl -s --max-time "$TIMEOUT" "http://$ip:8080/api/tags" 2>/dev/null || echo "[]")
        if [[ "$models" != "[]" && "$models" != "" ]]; then
            log "$name: Models available: $models"
        else
            warn "$name: No models found or API error"
        fi
        return 0
    else
        error "$name ($ip:8080): ✗ llama.cpp API not reachable"
        return 1
    fi
}

# Main verification
log "Starting MeYouWeDo cluster connectivity verification..."
log "Testing nodes: e540($E540_IP), mini($MINI_IP), iMac($IMAC_IP)"
echo "----------------------------------------"

# Test ping connectivity
log "Phase 1: Basic network connectivity (ping)"
test_ping "$E540_IP" "e540"
test_ping "$MINI_IP" "mini" 
test_ping "$IMAC_IP" "iMac"
echo

# Test SSH connectivity
log "Phase 2: SSH connectivity"
test_ssh "$E540_IP" "$SSH_USER" "e540"
# Note: mini and iMac might have different usernames
test_ssh "$MINI_IP" "ai_hub" "mini"  # Assuming ai_hub for mini
test_ssh "$IMAC_IP" "ai_lab" "iMac"   # Assuming ai_lab for iMac
echo

# Test service availability
log "Phase 3: Service availability"
# Test llama.cpp on mini (port 8080 as specified)
test_llama_cpp "$MINI_IP" "mini"

# Test potential services on e540 (adjust as needed)
test_service "$E540_IP" "80" "HTTP" "e540"
test_service "$E540_IP" "443" "HTTPS" "e540"
test_service "$E540_IP" "11434" "Ollama/LiteLLM" "e540"  # Common default
test_service "$E540_IP" "8080" "Alternative API" "e540"

# Test services on iMac
test_service "$IMAC_IP" "80" "HTTP" "iMac"
test_service "$IMAC_IP" "443" "HTTPS" "iMac"
test_service "$IMAC_IP" "11434" "Ollama" "iMac"

echo
log "Verification complete. Check results above."
log "Next steps:"
log "1. Replace [IP_ADDRESS] placeholders with actual IPs in this script"
log "2. Verify SSH credentials per node (may differ)"
log "3. Check specific service ports for each node's role"
log "4. Consider setting up SSH key authentication for better security"