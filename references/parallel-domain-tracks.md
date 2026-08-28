# Parallel Domain Tracks

Use the runtime scanner output and the current request as the source of truth. The domain names below are routing labels, not a fixed allowlist.

## Domain Classification

Infer one or more domains from the request, target files, framework, package files, and repository instructions:

| Domain | Signals and typical work |
| --- | --- |
| frontend | UI, UX, websites, CSS, HTML, Astro, React, Vue, Svelte, responsive behavior, accessibility |
| backend | server, Spring Boot, Node API, controllers, services, gateways, authentication |
| database | SQL, schema, migration, MySQL, PostgreSQL, ORM, indexes, data model |
| api | REST, GraphQL, OpenAPI, request/response contracts, integrations, webhooks |
| testing | unit, integration, E2E, Playwright, coverage, regression |
| devops | CI/CD, Docker, deployment, infrastructure, Nginx, CDN, monitoring |
| seo | metadata, structured data, sitemap, hreflang, search visibility, GEO |
| documentation | README, manual, API docs, requirements, changelog, handoff |
| security | auth, permissions, secrets, vulnerability, threat model, compliance |
| data | analytics, events, dashboards, reporting, ETL, metrics |
| product | requirements, conversion, content, onboarding, pricing, user flows |
| research | web research, comparison, current information, source gathering |

## Parallel Execution Contract

After selecting relevant skills, group them into independent tracks. Typical tracks are:

1. **Context and architecture:** existing patterns, boundaries, dependencies, risks.
2. **Domain implementation:** the requested frontend/backend/database/API/product work.
3. **Quality and testing:** correctness, edge cases, accessibility, performance, regression checks.
4. **Security and operations:** only when relevant to the task.
5. **SEO/content/research:** only when relevant to the task.
6. **Documentation and handoff:** update required project docs and report the change.

Each track returns the local skill names it read, concrete findings, proposed changes, conflicts, and verification checks. Independent tracks may be delegated concurrently. Never let multiple tracks edit the same files at the same time; prefer one coordinator-owned edit pass after the findings are merged.

## Conflict Resolution

Use this order:

1. User requirements and repository instructions.
2. Existing architecture, public contracts, security, and data integrity.
3. Correctness, tests, accessibility, and operational safety.
4. The smallest maintainable implementation.
5. Product and visual preferences.
6. Optional embellishments.

Do not combine incompatible recommendations merely to represent more skills. A skill counts as used when its constraints or findings materially influenced a decision, even when an optional recommendation was rejected.

## Usage Ledger And Report

Track every selected skill:

| Skill | Read | Material contribution | Applied result | Status |
| --- | --- | --- | --- | --- |
| `skill-name` | yes/no | short finding | file/state/effect | used/skipped |

Only skills with a material contribution count toward the final number. The final response must include:

```text
使用了本地 N 个相关 skills 进行了优化，分别做到了：
- `skill-a`: concrete effect
- `skill-b`: concrete effect

验证：commands, browser checks, tests, or research sources completed.
跳过：relevant skills not used and the reason, only when useful.
```

Use the user's language and factual results. Never claim a skill was used when it was only discovered or read.
