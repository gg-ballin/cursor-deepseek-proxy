#!/bin/bash
set -e
cd "$(dirname "$0")"

echo "Setting up Python environment..."
if [ ! -d ".venv" ]; then
  python3 -m venv .venv
fi
# shellcheck disable=SC1091
source .venv/bin/activate
pip install -q -r requirements.txt

echo "Starting DeepSeek V4 Proxy..."
python proxy.py &
PROXY_PID=$!

echo "Waiting for proxy on http://127.0.0.1:9000..."
for _ in $(seq 1 15); do
  if ! kill -0 "$PROXY_PID" 2>/dev/null; then
    echo "ERROR: Proxy process exited. Install deps with: pip install -r requirements.txt"
    wait "$PROXY_PID" 2>/dev/null || true
    exit 1
  fi
  if curl -s -o /dev/null http://127.0.0.1:9000/v1/models 2>/dev/null; then
    break
  fi
  sleep 1
done

if ! curl -s -o /dev/null http://127.0.0.1:9000/v1/models 2>/dev/null; then
  echo "ERROR: Proxy did not become reachable on port 9000."
  kill "$PROXY_PID" 2>/dev/null || true
  exit 1
fi

echo "Proxy running (PID $PROXY_PID)"
echo "Starting Cloudflare Tunnel..."
cloudflared tunnel --url http://127.0.0.1:9000
