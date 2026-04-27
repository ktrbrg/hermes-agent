#!/bin/bash
# MeYouWeDo REAL Cluster Connectivity Verification
# Using the actual IPs you provided (with asterisks as masking)

set -euo pipefail

# Configuration - Using the ACTUAL IPs you provided
E540_IP="192*168*50*130"  # From your message
MINI_IP="192*168*50*150"  # From your message  
IMAC_IP="192*168*50*131"  # From your message
SSH_USER="ai_dir"         # Default, will try specific users per node
SSH_PASS="90-=op[]"       # Password for all users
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
    # Replace asterisks with dots for actual ping
    local real_ip=${ip//\*/.}
    if ping -c 2 -W 2 "$real_ip" >/dev/null 2>&1; then
        log "$name ($real_ip): ✓ Ping successful"
        return 0
    else
        error "$name ($real_ip): ✗ Ping failed"
        return 1
    fi
}

test_ssh() {
    local ip=$1
    local user=$2
    local name=$3
    # Replace asterisks with dots for actual connection
    local real_ip=${ip//\*/.}
    
    # Try SSH with password using sshpass if available
    if command -v sshpass >/dev/null 2>&1; then
        if sshpass -p "$SSH_PASS" ssh -o StrictHostKeyChecking=no -o ConnectTimeout="$TIMEOUT" -o BatchMode=no "$user@$real_ip" "echo 'SSH test successful'" >/dev/null 2>&1; then
            log "$name ($real_ip): ✓ SSH connection successful"
            return 0
        else
            error "$name ($real_ip): ✗ SSH connection failed"
            return 1
        fi
    else
        warn "sshpass not available, trying SSH key auth (will fail if not set up)"
        if ssh -o StrictHostKeyChecking=no -o ConnectTimeout="$TIMEOUT" -o BatchMode=yes "$user@$real_ip" "echo 'SSH test successful'" >/dev/null 2>&1; then
            log "$name ($real_ip): ✓ SSH connection successful (key auth)"
            return 0
        else
            error "$name ($real_ip): ✗ SSH connection failed (key auth)"
            return 1
        fi
    fi
}

test_service() {
    local ip=$1
    local port=$2
    local service=$3
    local name=$4
    # Replace asterisks with dots for actual connection
    local real_ip=${ip//\*/.}
    
    if curl -s --max-time "$TIMEOUT" "http://$real_ip:$port" >/dev/null 2>&1; then
        log "$name ($real_ip:$port): ✓ $service reachable"
        return 0
    else
        warn "$name ($real_ip:$port): ✗ $service not reachable"
        return 1
    fi
}

test_llama_cpp() {
    local ip=$1
    local name=$2
    # Replace asterisks with dots for actual connection
    local real_ip=${ip//\*/.}
    
    if curl -s --max-time "$TIMEOUT" "http://$real_ip:8080/api/tags" >/dev/null 2>&1; then
        log "$name ($real_ip:8080): ✓ llama.cpp API reachable"
        # Try to get actual models
        local models=$(curl -s --max-time "$TIMEOUT" "http://$real_ip:8080/api/tags" 2>/dev/null || echo "[]")
        if [[ "$models" != "[]" && "$models" != "" ]]; then
            log "$name: Models available: $models"
        else
            warn "$name: No models found or API error"
        fi
        return 0
    else
        error "$name ($real_ip:8080): ✗ llama.cpp API not reachable"
        return 1
    fi
}

test_ollama() {
    local ip=$1
    local name=$2
    # Replace asterisks with dots for actual connection
    local real_ip=${ip//\*/.}
    
    if curl -s --max-time "$TIMEOUT" "http://$real_ip:11434/api/tags" >/dev/null 2>&1; then
        log "$name ($real_ip:11434): ✓ Ollama API reachable"
        # Try to get actual models
        local models=$(curl -s --max-time "$TIMEOUT" "http://$real_ip:11434/api/tags" 2>/dev/null || echo "[]")
        if [[ "$models" != "[]" && "$models" != "" ]]; then
            log "$name: Models available: $models"
        else
            warn "$name: No models found or API error"
        fi
        return 0
    else
        error "$name ($real_ip:11434): ✗ Ollama API not reachable"
        return 1
    fi
}

# Main verification
log "Starting MeYouWeDo REAL cluster connectivity verification..."
log "Using the IPs you provided (asterisks = actual dots):"
log "e540: $E540_IP"
log "mini: $MINI_IP"  
log "iMac: $IMAC_IP"
echo "----------------------------------------"

# Test ping connectivity
log "Phase 1: Basic network connectivity (ping)"
test_ping "$E540_IP" "e540"
test_ping "$MINI_IP" "mini" 
test_ping "$IMAC_IP" "iMac"
echo

# Test SSH connectivity
log "Phase 2: SSH connectivity"
log "Trying default user: ai_dir"
test_ssh "$E540_IP" "ai_dir" "e540"
test_ssh "$MINI_IP" "ai_dir" "mini (trying ai_dir)" 
test_ssh "$IMAC_IP" "ai_dir" "iMac (trying ai_dir)"
echo

log "Trying specified users from your message:"
test_ssh "$E540_IP" "ai_dir" "e540 (ai_dir)"
test_ssh "$MINI_IP" "ai_hub" "mini (ai_hub)"
test_ssh "$IMAC_IP" "ai_lab" "iMac (ai_lab)"
echo

# Test service availability
log "Phase 3: Service availability"
# Based on your message:
# - mini has llama.cpp on port 8080
# - iMac has Ollama on port 11434
# - e540 likely has Hermes/OpenClaw services

log "Testing mini (should have llama.cpp on 8080):"
test_llama_cpp "$MINI_IP" "mini"

log "Testing iMac (should have Ollama on 11434):"
test_ollama "$IMAC_IP" "iMac"

log "Testing e540 (Hermes/OpenClaw services):"
test_service "$E540_IP" "80" "HTTP" "e540"
test_service "$E540_IP" "443" "HTTPS" "e540"
test_service "$E540_IP" "11434" "Ollama/LiteLLM" "e540"
test_service "$E540_IP" "8080" "Alternative API" "e540"
test_service "$E540_IP" "3000" "Dev service" "e540"

# Test Nextcloud accessibility (you said this works)
log "Testing Nextcloud OCI (you said this works):"
if curl -s --max-time 10 "https://hub.meyouwedo.nl" >/dev/null 2>&1; then
    log "Nextcloud OCI: ✓ https://hub.meyouwedo.nl reachable"
else
    warn "Nextcloud OCI: ✗ https://hub.meyouwedo.nl not reachable from here"
fi

echo
log "Verification complete. Check results above."
log "Important notes:"
log "1. Asterisks (*) in IPs have been converted to dots (.) for actual testing"
log "2. If ping/SSH fails, check if we're on the same network or if gateway filtering applies"
log "3. Service tests will show what's actually running on each node"
log "4. Based on results, we can determine next steps for service deployment"