# Install and Config

## Goal

Set up `memory-lancedb-pro` as the active OpenClaw memory plugin on a fresh machine.

## Recommended plugin location

Clone or place the plugin at:

```text
~/.openclaw/workspace/plugins/memory-lancedb-pro
```

## Verify plugin path wiring

```bash
openclaw config get agents.defaults.workspace
openclaw config get plugins.load.paths
openclaw config get plugins.slots.memory
openclaw config get plugins.entries.memory-lancedb-pro
```

Expected shape:
- plugin path includes the plugin directory
- `plugins.slots.memory` is `memory-lancedb-pro`
- plugin entry exists and is enabled

## Known-good config

Use this as a practical starting point for local Ollama embeddings:

```json
{
  "plugins": {
    "load": {
      "paths": [
        "/Users/<you>/.openclaw/workspace/plugins/memory-lancedb-pro"
      ]
    },
    "slots": {
      "memory": "memory-lancedb-pro"
    },
    "entries": {
      "memory-lancedb-pro": {
        "enabled": true,
        "config": {
          "embedding": {
            "apiKey": "ollama",
            "model": "nomic-embed-text",
            "baseURL": "http://127.0.0.1:11434/v1",
            "dimensions": 768,
            "provider": "openai-compatible"
          },
          "autoRecall": true,
          "autoCapture": true,
          "captureAssistant": true,
          "enableManagementTools": true,
          "autoRecallMinLength": 6,
          "autoRecallMinRepeated": 2,
          "retrieval": {
            "mode": "hybrid",
            "minScore": 0.05,
            "hardMinScore": 0.05,
            "candidatePoolSize": 10,
            "filterNoise": false,
            "rerank": "none"
          }
        }
      }
    }
  }
}
```

## Why these values worked well

- `nomic-embed-text` is lightweight and worked locally via Ollama
- `dimensions: 768` must match the embedding model output
- `autoCapture` + `autoRecall` makes the plugin actually useful in daily chat
- low `minScore` and `hardMinScore` help short Chinese preference memories recall reliably
- `rerank: none` avoids extra moving parts during initial stabilization

## Restart after config changes

```bash
openclaw gateway restart
```

## Post-config checks

```bash
openclaw status
openclaw memory-pro stats
openclaw logs --plain --limit 200
```
