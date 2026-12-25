---
name: interrogate
description: "Use for \"interrogate\", \"adversarial review\", \"multi-model review\", \"challenge this\", \"stress test this code\", \"find blind spots\", or \"tear this apart\". Adversaries try to break a change or design, and only findings proven by a run survive."
disable-model-invocation: true
---

# Interrogate

Adversaries try to break a change or a design. A finding survives only when a run proves it. Report the findings. Do not apply fixes.

## Frame

Review only the assigned scope. Restate the intended behavior from the brief and available evidence. Report unclear assumptions to the director.

## Probe and verify

Try to break the contract with a focused test, command, or non-destructive experiment against the real code. Check edge cases and affected callers. For a design, probe the current behavior. Don't edit the working tree, create worktrees or launch nested agents.

Reproduce each suspected failure. Drop findings that don't violate the intent or lack evidence. Merge duplicates by root cause. Separate untested risks from verified findings.

## Output

For each verified finding, give the location, reproducing command, actual output, expected behavior and user impact. If none survive, say “no verified findings” and name any verification gaps. The director can request an independent rerun by another worker.
