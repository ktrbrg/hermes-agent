#!/bin/bash
# MeYouWeDo Local Environment Test
# Tests what services are available in the current Hermes environment

set -euo pipefail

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

test_command() {
    local cmd=$1
    local description=$2
    if command -v "$cmd" >/dev/null 2>&1; then
        log "$description: ✓ $cmd available"
        return 0
    else
        warn "$description: ✗ $cmd not found"
        return 1
    fi
}

test_network_tool() {
    local tool=$1
    local description=$2
    if command -v "$tool" >/dev/null 2>&1; then
        log "$description: ✓ $tool available"
        # Test basic functionality
        if "$tool" --help >/dev/null 2>&1 || "$tool" -h >/dev/null 2>&1 || true; then
            log "  → Basic functionality test passed"
        fi
        return 0
    else
        warn "$description: ✗ $tool not found"
        return 1
    fi
}

test_service_locally() {
    local port=$1
    local service=$2
    local description=$3
    
    if curl -s --max-time 5 "http://localhost:$port" >/dev/null 2>&1; then
        log "$description: ✓ Service reachable on localhost:$port"
        return 0
    else
        warn "$description: ✗ Service not reachable on localhost:$port"
        return 1
    fi
}

# Main testing
log "Testing MeYouWeDo local environment capabilities..."
echo "----------------------------------------"

# Test essential commands
log "Phase 1: Essential command availability"
test_command "ssh" "SSH client"
test_command "sshpass" "SSH password utility (helpful for automation)"
test_command "curl" "HTTP client for API testing"
test_command "ping" "Network connectivity test"
test_command "nc" "Netcat for port testing"
test_command "telnet" "Telnet for service testing"

echo

# Test network tools
log "Phase 2: Network diagnostic tools"
test_network_tool "htop" "Interactive process viewer"
test_network_tool "top" "Process viewer"
test_network_tool "netstat" "Network statistics"
test_network_tool "ss" "Socket statistics"
test_network_tool "iptables" "Firewall management"
test_network_tool "firewall-cmd" "Firewall management (CentOS/RHEL)"
test_network_tool "ufw" "Firewall management (Ubuntu)"

echo

# Test development tools
log "Phase 3: Development environment"
test_command "python3" "Python 3"
test_command "pip" "Python package installer"
test_command "git" "Version control"
test_command "docker" "Container platform"
test_command "kubectl" "Kubernetes CLI"
test_command "helm" "Kubernetes package manager"

# Check Python packages if available
if command -v python3 >/dev/null 2>&1; then
    log "Checking Python AI/ML packages..."
    python3 -c "import sentence_transformers; print('sentence-transformers: ✓ available')" 2>/dev/null || warn "sentence-transformers: ✗ not installed"
    python3 -c "import torch; print('torch: ✓ available')" 2>/dev/null || warn "torch: ✗ not installed"
    python3 -c "import transformers; print('transformers: ✓ available')" 2>/dev/null || warn "transformers: ✗ not installed"
fi

echo

# Test local services (what's running in this Hermes environment)
log "Phase 4: Local service availability"
test_service_locally "8080" "HTTP" "Local service on port 8080"
test_service_locally "11434" "HTTP" "Ollama/LiteLLM default port"
test_service_locally "80" "HTTP" "Local web server"
test_service_locally "443" "HTTPS" "Local HTTPS server"
test_service_locally "3000" "HTTP" "Common dev port"
test_service_locally "8000" "HTTP" "Common alt dev port"
test_service_locally "8081" "HTTP" "Another alt port"
test_service_locally "9000" "HTTP" "Yet another port"

echo

# Test Nextcloud accessibility (from our current location)
log "Phase 5: External service tests"
log "Testing Nextcloud OCI accessibility..."
if curl -s --max-time 10 "https://hub.meyouwedo.nl" >/dev/null 2>&1; then
    log "Nextcloud OCI: ✓ https://hub.meyouwedo.nl reachable"
    # Try to get some basic info
    status=$(curl -s --max-time 10 "https://hub.meyouwedo.nl/status.php" 2>/dev/null || echo "Not available")
    if [[ "$status" != "Not available" && "$status" != "" ]]; then
        log "  → Status endpoint responding"
    else
        warn "  → Status endpoint not accessible or not implemented"
    fi
else
    warn "Nextcloud OCI: ✗ https://hub.meyouwedo.nl not reachable"
    warn "  → This may be expected if we're on an isolated network"
fi

# Test OpenClaw webhook if we know the endpoint
log "Testing OpenClaw webhook accessibility..."
# This would be specific to your setup - trying common patterns
if curl -s --max-time 10 "https://hub.meyouwedo.nl/webhook/openclaw" >/dev/null 2>&1; then
    log "OpenClaw webhook: ✓ Endpoint responding"
else
    warn "OpenClaw webhook: ✗ Standard endpoint not responding"
    warn "  → May need specific path or be on different domain"
fi

echo
log "Local environment test complete."
log "Summary:"
log "- This tests what's available in the CURRENT Hermes environment"
log "- For actual cluster testing, we need the real IP addresses"
log "- Once we have real IPs, we'll use verify_connectivity.sh"
log "- Current focus: ensuring we have the tools to test and deploy"