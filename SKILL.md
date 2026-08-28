---
name: local-skills-orchestrator
description: Use when the user gives an implementation, optimization, audit, redesign, or research request and expects local skills to be discovered dynamically, classified by the actual task domain, combined in parallel, applied, verified, and reported with the exact skills used and their effects.
---

# Local Skills Orchestrator

Use this skill as a runtime coordinator for any domain. Frontend is only one possible category. The local skill inventory is never a fixed list: rescan it on every invocation so skills downloaded later are included automatically.

## Non-Negotiable Rules

- Do not edit a skill just because it was discovered. Read each selected skill's `SKILL.md` and use its instructions as a review track.
- Count a skill as "used" only when its instructions materially informed a recommendation, implementation, asset, test, or verification result.
- Preserve the existing framework, design system, copy, routing, and behavior unless the user asks for a replacement.
- Resolve conflicting design advice by choosing one coherent direction for the product and documenting rejected alternatives. Do not combine mutually exclusive palettes or visual systems.
- Keep edits focused on the user's requested scope. Do not change unrelated modules, sibling projects, database, payment, or deployment code unless the requested task requires an explicit contract update.
- Never claim that a skill ran in parallel if no parallel delegation mechanism was available. Parallelize independent review tracks when the runtime supports it; otherwise execute the tracks in one coordinated pass.
- Follow the repository's local instructions, including `AGENTS.md`, before editing project files.

## Workflow

1. **Read context.** Inspect the target frontend, its local instructions, package scripts, current git diff, and available browser/build tooling.
2. **Scan all local skills.** Run `scripts/scan-local-skills.ps1 -Json`. It searches standard agent roots, newly discovered `skills` directories, the current workspace, and explicit extra roots; it deduplicates copies by frontmatter `name`.
3. **Classify the request dynamically.** Infer one or more task domains from the user's request and repository context, such as frontend, backend, database, API, testing, DevOps, SEO, documentation, security, data, product, or research. Select every local skill whose description/body is relevant to the inferred domains, plus cross-cutting quality skills.
4. **Read selected instructions.** Read the complete `SKILL.md` for every selected skill. Follow any directly referenced local files needed by that skill. Do not load unrelated resources.
5. **Run review tracks in parallel.** Use the track model in `references/parallel-frontend-tracks.md`. Delegate independent tracks in parallel when supported. Each track returns constraints, proposed changes, risks, and verification checks; the coordinator owns the final synthesis and file edits.
6. **Synthesize before editing.** Build a short decision table: keep, adapt, or reject each materially conflicting recommendation. Keep one coherent visual language and respect existing product constraints.
7. **Implement.** Make the smallest complete set of frontend edits. Include loading, empty, error, responsive, keyboard, reduced-motion, and overflow states when applicable. Use existing icon/component libraries and project conventions.
8. **Verify.** Run the narrowest relevant lint/typecheck/build/test commands. Use browser inspection or screenshots when available. Check desktop and mobile widths, console errors, asset loading, accessibility basics, and layout overflow.
9. **Report exact usage.** Distinguish discovered frontend skills, read/consulted skills, actually used skills, and skipped skills. The final response must include this Chinese sentence with the real count and concrete effects:
   `使用了本地 N 个前端 skills 进行了优化，分别做到了：...`
   Replace `N` and the ellipsis with factual results; do not inflate the count.

## Routing

- Use `scripts/scan-local-skills.ps1` for inventory, domain classification, and deduplication.
- Use `references/parallel-domain-tracks.md` for track assignment, conflict resolution, and the final usage report.

## Selection Boundary

The scanner is heuristic and domain-neutral. It extracts signals for frontend, backend, database, API, testing, DevOps, SEO, documentation, security, data, product, and research. The coordinator must still inspect the skill and target before deciding whether it is materially relevant.

This allows newly downloaded skills to participate without editing this skill's source or maintaining a hardcoded allowlist.

## Validation

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\scan-local-skills.ps1 -Json
```

Validate the skill file itself with the shared-skill organizer:

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\create-shared-agent-skills\scripts\organize-agent-skills.ps1" -Validate
```
