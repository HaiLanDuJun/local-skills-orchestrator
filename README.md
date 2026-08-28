# Local Skills Orchestrator (本地技能编排调度器)

[English](#english) | [中文说明](#chinese)

---

<a name="chinese"></a>
## 📖 中文说明

`local-skills-orchestrator` 是一个通用型本地 Skills 动态发现、按领域分类、并行编排与质量验证的协调器 Skill。

### ✨ 核心特性

- **动态发现与去重**：不硬编码 Skills 列表，每次执行时自动扫描本地标准目录（如 `.claude/skills`、`.gemini/skills`、`.agent/skills` 等），依据 Frontmatter `name` 自动去重。
- **全领域智能分类**：支持前端 (Frontend)、后端 (Backend)、数据库 (Database)、API、测试 (Testing)、DevOps、SEO、文档 (Docs)、安全 (Security)、数据 (Data)、产品规划与研究等多领域标签。
- **并行轨道协调**：将独立领域的评审与修改拆分为多个并行轨道，由协调器集中仲裁冲突并保持代码与设计风格一致性。
- **严谨使用报告**：严格区分“已发现”、“已阅读”、“实际采纳”与“跳过”的技能，提供清晰真实的落地成效报告。

### 📁 目录结构

```text
local-skills-orchestrator/
├── SKILL.md                          # 核心技能说明与调度流程
├── README.md                         # 中英文说明文档
├── references/
│   └── parallel-domain-tracks.md     # 领域并行轨道划分与冲突决策规范
└── scripts/
    └── scan-local-skills.ps1         # 本地技能动态扫描、分类与去重脚本 (PowerShell)
```

### 🚀 验证与运行

运行技能扫描脚本：
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\scan-local-skills.ps1 -Json
```

使用共享 Skill 规范进行校验：
```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\create-shared-agent-skills\scripts\organize-agent-skills.ps1" -Validate
```

---

<a name="english"></a>
## 🌐 English

`local-skills-orchestrator` is a coordinator skill designed for dynamic local skills discovery, domain classification, parallel orchestration, and verification.

### ✨ Features

- **Dynamic Discovery & Deduplication**: Avoids hardcoded skill lists by scanning local agent directories (`.claude/skills`, `.gemini/skills`, `.agent/skills`, etc.) dynamically on each run and deduplicating by frontmatter `name`.
- **Multi-Domain Classification**: Supports taxonomy across Frontend, Backend, Database, API, Testing, DevOps, SEO, Documentation, Security, Data, Product, and Research.
- **Parallel Track Orchestration**: Breaks down independent reviews into parallel tracks, resolves conflicts centrally, and ensures architectural and visual consistency.
- **Auditable Usage Reporting**: Clearly distinguishes between discovered, consulted, applied, and skipped skills with precise effect reporting.

### 📁 Structure

```text
local-skills-orchestrator/
├── SKILL.md                          # Skill definition and coordination workflow
├── README.md                         # Bilingual documentation
├── references/
│   └── parallel-domain-tracks.md     # Parallel track framework & resolution guide
└── scripts/
    └── scan-local-skills.ps1         # PowerShell scanning, classification & deduplication script
```

### 🚀 Usage & Validation

Run the scanner:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\scan-local-skills.ps1 -Json
```

Validate with the shared-skill organizer:
```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\create-shared-agent-skills\scripts\organize-agent-skills.ps1" -Validate
```
