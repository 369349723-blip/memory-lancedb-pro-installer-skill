#!/usr/bin/env bash
set -euo pipefail

# Install and wire memory-lancedb-pro for OpenClaw using local Ollama embeddings.
# This script is intentionally conservative: it sets up plugin loading/config,
# ensures nomic-embed-text is available, and restarts the gateway.

WORKSPACE="${OPENCLAW_WORKSPACE:-$HOME/.openclaw/workspace}"
PLUGIN_DIR="$WORKSPACE/plugins/memory-lancedb-pro"
CONFIG_PATH="${OPENCLAW_CONFIG_PATH:-$HOME/.openclaw/openclaw.json}"
PLUGIN_NAME="memory-lancedb-pro"

if ! command -v openclaw >/dev/null 2>&1; then
  echo "openclaw not found in PATH" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 not found in PATH" >&2
  exit 1
fi

if ! command -v ollama >/dev/null 2>&1; then
  echo "ollama not found in PATH" >&2
  exit 1
fi

if [ ! -d "$PLUGIN_DIR" ]; then
  echo "Plugin directory not found: $PLUGIN_DIR" >&2
  echo "Clone or place memory-lancedb-pro there first." >&2
  exit 1
fi

mkdir -p "$(dirname "$CONFIG_PATH")"
if [ ! -f "$CONFIG_PATH" ]; then
  echo '{}' > "$CONFIG_PATH"
fi

python3 - <<'PY'
import json, os
config_path=os.path.expanduser(os.environ.get('OPENCLAW_CONFIG_PATH', '~/.openclaw/openclaw.json'))
workspace=os.path.expanduser(os.environ.get('OPENCLAW_WORKSPACE', '~/.openclaw/workspace'))
plugin_dir=os.path.join(workspace, 'plugins', 'memory-lancedb-pro')
with open(config_path,'r',encoding='utf-8') as f:
    data=json.load(f)
plugins=data.setdefault('plugins', {})
load=plugins.setdefault('load', {})
paths=load.setdefault('paths', [])
if plugin_dir not in paths:
    paths.append(plugin_dir)
slots=plugins.setdefault('slots', {})
slots['memory']='memory-lancedb-pro'
entries=plugins.setdefault('entries', {})
entry=entries.setdefault('memory-lancedb-pro', {})
entry['enabled']=True
cfg=entry.setdefault('config', {})
cfg['embedding']={
    'apiKey':'ollama',
    'model':'nomic-embed-text',
    'baseURL':'http://127.0.0.1:11434/v1',
    'dimensions':768,
    'provider':'openai-compatible'
}
cfg['autoRecall']=True
cfg['autoCapture']=True
cfg['captureAssistant']=True
cfg['enableManagementTools']=True
cfg['autoRecallMinLength']=6
cfg['autoRecallMinRepeated']=2
cfg['retrieval']={
    'mode':'hybrid',
    'minScore':0.05,
    'hardMinScore':0.05,
    'candidatePoolSize':10,
    'filterNoise':False,
    'rerank':'none'
}
with open(config_path,'w',encoding='utf-8') as f:
    json.dump(data,f,ensure_ascii=False,indent=2)
print(config_path)
PY

echo "Ensuring Ollama embedding model exists..."
ollama pull nomic-embed-text

echo "Restarting OpenClaw gateway..."
openclaw gateway restart

echo

echo "Done. Suggested follow-up checks:"
echo "  openclaw status"
echo "  openclaw memory-pro stats"
echo "  openclaw logs --plain --limit 200"
