# Schema Repair

Use this only when logs clearly show a vector-dimension or vector-column mismatch.

## When to use

Errors like:
- `Vector dimension mismatch`
- `No vector column found to match with the query vector dimension`

## Back up first

```bash
python3 - <<'PY'
import os, shutil, datetime
base=os.path.expanduser('~/.openclaw/memory/lancedb-pro')
if os.path.exists(base):
    bak=base + '.bak-' + datetime.datetime.now().strftime('%Y%m%d-%H%M%S')
    shutil.copytree(base,bak)
    print(bak)
else:
    print('NO_DB')
PY
```

## Reset the broken DB directory

```bash
mv ~/.openclaw/memory/lancedb-pro ~/.openclaw/memory/lancedb-pro.reset-$(date +%Y%m%d-%H%M%S)
openclaw gateway restart
```

This forces the plugin to initialize a fresh database using the current config.

## After restart

Confirm logs show healthy init:

```bash
openclaw logs --plain --limit 200
```

Look for a line similar to:
- `memory-lancedb-pro: initialized successfully (embedding: OK, retrieval: OK, mode: hybrid, FTS: enabled)`

## Re-validate immediately

Store a known test memory and recall it.

If a previous backup matters, keep the backup path in a repair note so it can be mined manually later.
