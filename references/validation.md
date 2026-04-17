# Validation

Do not mark the install as complete until every check below passes.

## Runtime checks

```bash
openclaw status
openclaw memory-pro stats
openclaw logs --plain --limit 200
```

Desired signs:
- plugin is registered
- memory plugin is enabled
- logs show embedding OK and retrieval OK

## Functional checks

### 1. Store
Use a real memory:
- `老板不吃榴莲。`

### 2. List
Verify the memory exists with `memory_list(category="preference")`.

### 3. Recall
Test at least two phrasings:
- `不吃榴莲`
- `老板不吃什么`

Both should recall the stored memory.

## Cleanup check

If extra raw-chat memories were captured during setup:
- list category `other`
- forget the noisy entries
- keep the normalized preference/fact entry

## Final completion statement

Only claim success after:
- write works
- recall works
- any reset has a backup path recorded
