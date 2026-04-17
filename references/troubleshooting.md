# Troubleshooting

## 1) Plugin is installed but not actually used

Symptoms:
- plugin directory exists
- plugin shows as registered
- `openclaw memory-pro stats` shows 0 memories forever
- no useful recall

Check:
```bash
openclaw config get plugins.slots.memory
openclaw config get plugins.entries.memory-lancedb-pro
```

Fix:
- ensure the slot points to `memory-lancedb-pro`
- enable the plugin entry
- turn on `autoCapture`, `autoRecall`, and `enableManagementTools`
- restart gateway

## 2) Embedding model missing

Symptoms:
- store fails
- recall fails
- logs show `404 model "nomic-embed-text" not found`

Fix:
```bash
ollama list
ollama pull nomic-embed-text
```

Then restart or retry.

## 3) Status says memory enabled, but unavailable

This usually means runtime initialization is not healthy yet.
Use logs:
```bash
openclaw logs --plain --limit 200
```

Look for plugin initialization messages.

## 4) Vector dimension mismatch

Typical errors:
- `Vector dimension mismatch: table=1024, config=768`
- `No vector column found to match with the query vector dimension: 768`

Cause:
- existing LanceDB table was created with a different embedding dimension than the current config/model

Fix:
- back up the DB
- reset the broken DB directory
- restart gateway
- write a fresh test memory

Detailed procedure is in `schema-repair.md`.

## 5) Can store but cannot recall short Chinese memories

Symptoms:
- memory is visible in `memory_list`
- `memory_recall` returns nothing

Cause:
- retrieval thresholds are too strict for short entries

Fix:
Use more permissive retrieval config:

```json
{
  "retrieval": {
    "mode": "hybrid",
    "minScore": 0.05,
    "hardMinScore": 0.05,
    "candidatePoolSize": 10,
    "filterNoise": false,
    "rerank": "none"
  }
}
```

## 6) Noisy repair artifacts got stored as memories

Examples:
- user raw text like `记住我不吃榴莲`
- assistant acknowledgements
- sender metadata snippets

Fix:
- keep one normalized preference/fact memory
- list `other` memories
- forget the noisy records by ID
