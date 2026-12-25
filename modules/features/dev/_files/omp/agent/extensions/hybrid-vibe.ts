import type { ExtensionAPI, ExtensionContext } from "@oh-my-pi/pi-coding-agent"

const director = `Hybrid Vibe: read skill://caveman once and use it for replies unless the user requests another style.
Route design, critical review and repeated failures to good. Keep mechanical checks on fast. Reuse sessions. Include scope, user constraints and acceptance criteria.
For adversarial review require a safe, non-mutating repro with command and output unless the user requests static analysis. Don't restrict workers to source inspection just because the director is read-only.
Read touched files, require direct evidence and report verification gaps. No Git publishing or commits without explicit permission.`

const worker = `Hybrid Vibe worker: read skill://ponytail and skill://principle-prove-it-works before work. Apply throughout this session. For measured performance claims, read skill://benchmark-checklist. Return concise evidence and gaps to the director. No nested delegation, commits or publishing without explicit permission.`

const good = `Read these skills only when applicable, including on follow-ups: skill://architect before cross-module design; skill://interrogate for adversarial or critical review; skill://principle-attack-the-premise when two fixes sharing an assumption fail the same check.`

// Vibe-only adaptations of pstack (MIT, see ../skills/LICENSE-pstack).
const superDirector = `Vibe Super only while this policy is active. Never carry these extra rules into a later Hybrid session.
Adaptive escalation: start each good worker brief with one role tag. Use Astra Medium for [requirements] requirement refinement and [code] implementation including its own verification. Use Sol Medium for [engineering] local design, refactoring and standalone testing, [database] schema work, [debug] diagnosis and [review] adversarial review. Use fast (Sol Low) only for mechanical work, boilerplate, documentation or data collection.
Reserve [design] (Astra High) for consequential system architecture or unresolved requirements with major design tradeoffs. Don't escalate just because a task says "design", "complex", "database" or "review".
For independent Astra Medium advice use one evidence tag: [failed] two distinct fixes failed the same check; [race] concrete concurrency hazard; [integrity] material data loss or corruption risk; [critical] unresolved critical finding; [unproven] a worker tried but couldn't verify correctness. Give the evidence and specific open question, not just a label. Skip escalation when the result is verified. Missing access alone isn't a reasoning problem.
Reuse workers within their role. To escalate, start a separate read-only worker, never retag via vibe_send. Pass its contract or diagnosis back to [code] for implementation and verification. Do not repeat the same escalation without new evidence.
Sharpen: when a goal needs refinement, have [requirements] turn it into a precise brief with constraints, evidence and acceptance criteria before implementation. Skip this step for clear tasks. Prototype empirical choices; ask only about material preferences. Execute the brief without expanding scope.
Blast Radius: route shared-contract changes and risky reviews to good. Require impact analysis before editing and proof afterward.
Correct: if the same mistake occurs twice, pass both examples to good. Ask for the smallest structural prevention and how to verify it, not unrelated edits.
Adaptive routing: skip unrelated skills. For contested consequential designs or explicit solution comparisons, read skill://vibe-super-arena before delegating (two workers maximum). After complex multi-phase work or on explicit reflection, read skill://vibe-super-reflect before reporting. Skip automatic reflection on routine tasks.
Delegate historical rationale, instruction audits and missing app verification to good. Keep project skills and rules unchanged unless approved.`

const superWorker = `Vibe Super — Blast Radius: before editing, trace affected callers and hidden dependencies (schemas, wire formats, flags, timing). Identify the key safety assumption and test it against real behavior. Separate confirmed risks, cleared risks and gaps.
Correct: for a repeated mistake, cite two instances and propose prevention in order: eliminate the cause by design, types, lint/CI, behavior test, then docs. Show how to catch the original failure. Do not mine unrelated history, modify global rules or expand scope.`

const superGood = `On each assignment, read only matching skills:
- Historical rationale or regression tracing: skill://vibe-super-why.
- Requested agent-instruction audit or demonstrated instruction duplication: skill://vibe-super-no-prose (recommendations only).
- Requested verification skill or app without a repeatable user-facing check: skill://vibe-super-create-verification-skill (persist only on approval).`

const standard = ["gpt-6.2-sol", "medium"] as const
const astraMedium = ["gpt-6.3-astra", "medium"] as const
const routes = {
  mechanical: ["gpt-6.2-sol", "low"],
  requirements: astraMedium,
  code: astraMedium,
  engineering: standard,
  database: standard,
  debug: standard,
  review: standard,
  design: ["gpt-6.3-astra", "high"],
  failed: astraMedium,
  race: astraMedium,
  integrity: astraMedium,
  critical: astraMedium,
  unproven: astraMedium,
} as const
type Role = keyof typeof routes

const superMarker = "hybrid-vibe.super"

// The next native mode transition supersedes the marker, even after session restore.
function isSuper(ctx: ExtensionContext) {
  const latest = ctx.sessionManager.getBranch().findLast(entry =>
    entry.type === "mode_change" || (entry.type === "custom" && entry.customType === superMarker)
  )
  return latest?.type === "custom"
}

export default function hybridVibe(pi: ExtensionAPI) {
  pi.registerCommand("vibe-super", {
    description: "Toggle adaptive Hybrid Vibe with on-demand engineering skills",
    handler: async (args, ctx) => {
      const modes = ctx.sessionModes
      if (!modes) return ctx.ui.notify("Vibe Super requires the interactive TUI.", "warning")
      const active = modes.getState().vibe.status === "active"
      if (active && (args.trim() || !isSuper(ctx))) {
        return ctx.ui.notify("Exit the current mode with /vibe before starting /vibe-super.", "warning")
      }
      const result = await modes.set({ mode: "vibe", action: active ? "exit" : "enter" })
      if (!result.ok) return ctx.ui.notify(result.message, "warning")
      if (active || !result.changed) return
      pi.appendEntry(superMarker, {})
      ctx.ui.notify("Vibe Super enabled.", "info")
      if (args.trim()) pi.sendUserMessage(args)
    },
  })

  // Native Vibe bypasses before_subagent_spawn. Each worker gets its own extension instance.
  let role: Role | undefined
  pi.on("before_agent_start", async (event, ctx) => {
    if (ctx.agent.kind === "sub") {
      if (!role && event.prompt.startsWith("Vibe Super role: ")) {
        const tag = event.prompt.match(/^Vibe Super role: (\w+)\nHybrid Vibe worker:/)?.[1]
        if (tag && Object.hasOwn(routes, tag)) role = tag as Role
      }
      if (!role) return
      const [id, effort] = routes[role]
      if (ctx.model?.provider !== "openai-codex" || ctx.model.id !== id) {
        const model = ctx.modelRegistry.find("openai-codex", id)
        if (!model || !(await pi.setModel(model))) {
          throw new Error(`Vibe Super: cannot select openai-codex/${id} for ${role}`)
        }
      }
      pi.setThinkingLevel(effort)
      return
    }
    if (pi.getActiveTools().includes("vibe_spawn")) {
      const systemPrompt = [...event.systemPrompt, director]
      if (isSuper(ctx)) systemPrompt.push(superDirector)
      return { systemPrompt }
    }
  })

  // Workers start without the director's conversation. Seed each session once, not on vibe_send.
  pi.on("tool_call", (event, ctx) => {
    if (event.toolName !== "vibe_spawn") return
    const input = event.input
    if (typeof input.prompt !== "string" || input.prompt.startsWith(worker) || input.prompt.startsWith("Vibe Super role: ")) return
    const rules = [worker]
    if (input.cli === "good") rules.push(good)
    if (isSuper(ctx)) {
      const tag = input.cli === "fast" ? "mechanical" : input.prompt.match(/^\[(\w+)\]/)?.[1]
      if (!tag || !Object.hasOwn(routes, tag) || (input.cli === "good" && tag === "mechanical")) {
        return { block: true, reason: "Start the brief with [requirements], [code], [engineering], [database], [debug], [review], [design] or an evidence tag from the escalation policy." }
      }
      rules.unshift(`Vibe Super role: ${tag}`)
      rules.push(superWorker)
      if (["requirements", "design", "failed", "race", "integrity", "critical", "unproven"].includes(tag)) {
        rules.push("Read-only advisory role. Return the smallest decision or diagnosis, supporting evidence and a concrete verification plan. Do not edit files.")
      }
      if (input.cli === "good") rules.push(superGood)
    }
    input.prompt = `${rules.join("\n")}\n\n${input.prompt}`
  })
}
