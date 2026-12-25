---
name: vibe-super-why
description: Vibe Super only. Recover historical rationale or locate a regression.
disable-model-invocation: true
---

Trace the relevant behavior to its introduction and subsequent changes. Start with scoped git log -S/-G, blame or file history, then inspect relevant patches and available PR discussion. Use only authorized sources. For regressions, compare the failing and last known good behavior with a safe focused probe when possible. Never reset the user's checkout.

Cite commit IDs, source locations or discussion links. Distinguish what the author said, what the code does and what you infer. If the record is missing or incomplete, say what remains unknown. Do not invent intent or block unrelated work.
