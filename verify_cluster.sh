#!/bin/bash
# MeYouWeDo Cluster Verification - Corrected Settings

E540_IP="192*168*50*130"
MINI_IP="192*168*50*150" 
IMAC_IP="192*168*50*131"
PASSWORD="90-=op[]"

# Convert asterisks to dots for actual use
e540=${E540_IP//\*/.}
mini=${MINI_IP//\*/.}
imac=${IMAC_IP//\*/.}

echo "=== MeYouWeDo Cluster Verification ==="
echo "e540: $e540 (ai_dir)"
echo "mini: $mini (ai_hub)"
echo "iMac: $imac (ai_lab)"
echo ""

# Test 1: Ping connectivity
echo "1. Testing network connectivity (ping):"
ping -c 2 "$e540" >/dev/null 2>&1 && echo "   e540: ✓ reachable" || echo "   e540: ✗ not reachable"
ping -c 2 "$mini" >/dev/null 2>&1 && echo "   mini: ✓ reachable" || echo "   mini: ✗ not reachable"
ping -c 2 "$imac" >/dev/null 2>&1 && echo "   iMac: ✓ reachable" || echo "   iMac: ✗ not reachable"
echo ""

# Test 2: SSH connectivity with correct users
echo "2. Testing SSH connectivity:"
echo "   Testing e540 (ai_dir)..."
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 ai_dir@"$e540" "echo 'SSH to e540 successful'" 2>/dev/null && echo "   e540: ✓ SSH successful" || echo "   e540: ✗ SSH failed"

echo "   Testing mini (ai_hub)..."
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 ai_hub@"$mini" "echo 'SSH to mini successful'" 2>/dev/null && echo "   mini: ✓ SSH successful" || echo "   mini: ✗ SSH failed"

echo "   Testing iMac (ai_lab)..."
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 ai_lab@"$imac" "echo 'SSH to iMac successful'" 2>/dev/null && echo "   iMac: ✓ SSH successful" || echo "   iMac: ✗ SSH failed"
echo ""

# Test 3: Service verification
echo "3. Testing service availability:"
echo "   Testing mini:8080 (llama.cpp)..."
curl -s --max-time 5 "http://$mini:8080/api/tags" >/dev/null 2>&1 && echo "   mini:8080: ✓ llama.cpp API reachable" || echo "   mini:8080: ✗ llama.cpp API not reachable"

echo "   Testing iMac:11434 (Ollama)..."
curl -s --max-time 5 "http://$imac:11434/api/tags" >/dev/null 2>&1 && echo "   iMac:11434: ✓ Ollama API reachable" || echo "   iMac:11434: ✗ Ollama API not reachable"

echo "   Testing e540:80 (HTTP)..."
curl -s --max-time 5 "http://$e540:80" >/dev/null 2>&1 && echo "   e540:80: ✓ HTTP service reachable" || echo "   e540:80: ✗ HTTP service not reachable"

echo "   Testing e540:443 (HTTPS)..."
curl -s --max-time 5 "https://$e540:443" >/dev/null 2>&1 && echo "   e540:443: ✓ HTTPS service reachable" || echo "   e540:443: ✗ HTTPS service not reachable"
echo ""

# Test 4: Nextcloud accessibility
echo "4. Testing Nextcloud accessibility:"
curl -s --max-time 10 "https://hub.meyouwedo.nl" >/dev/null 2>&1 && echo "   https://hub.meyouwedo.nl: ✓ reachable" || echo "   https://hub.meyouwedo.nl: ✗ not reachable"
echo ""

# Test 5: Check for Qdrant on iMac (as suggested)
echo "5. Checking for Qdrant on iMac (suggested OpenClaw DB):"
curl -s --max-time 5 "http://$imac:6333" >/dev/null 2>&1 && echo "   iMac:6333: ✓ Qdrant API reachable" || echo "   iMac:6333: ✗ Qdrant API not on standard port"
curl -s --max-time 5 "http://$imac:6334" >/dev/null 2>&1 && echo "   iMac:6334: ✓ Qdrant API reachable" || echo "   iMac:6334: ✗ Qdrant API not on alternative port"

echo ""
echo "=== Verification Complete ==="
echo "Next steps based on results:"
echo "- If SSH fails: check username/password or consider SSH key setup"
echo "- If services fail: verify what's actually running on each node"
echo "- If Nextcloud works: external communication is functional"