---
name: vibe-super-create-verification-skill
description: Vibe Super only. Establish repeatable checks for an app without a verification procedure.
disable-model-invocation: true
---

Inspect the real entry point, existing checks and relevant user journeys. Reuse working project procedures. If verification is missing, run a focused safe check and propose a reusable local skill. Only create it when the user requests or approves a persistent verification skill; otherwise keep checks temporary. Never overwrite an existing skill or write global config.

For an approved new skill write .omp/skills/verify-<app>/SKILL.md with matching name and description frontmatter. Include setup, safe test data, how to start and stop the real app, and a small feature map: action, expected observable outcome, command or interaction, evidence and cleanup. Exercise a positive and a failure path where applicable. Use disposable data, no production writes or secrets. Run the instructions from a clean start and distinguish verified paths from blocked ones. Keep the skill scoped to this project.
