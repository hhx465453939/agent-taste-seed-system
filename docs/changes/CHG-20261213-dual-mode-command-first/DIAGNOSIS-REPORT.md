# 独立深度探查报告与纠偏表（DIAGNOSIS-REPORT）

- **变更编号**：`CHG-20261213-dual-mode-command-first`
- **探查日期**：2026-12-13
- **探查基线**：仓库 `main` 分支 `8126504`（`v3.1.0`）
- **探查方式**：代码图谱（`codebase-memory-mcp`）+ 仓库源码直读 + 本机多 Agent 配置与技能目录实测

---

## 一、背景与三项诉求

用户希望一次性落地三件事，并交由 DeepSeek-Harness（`dsh`）执行开发与本机部署：

1. **修复并升级本机共享 `taste` skill 至 `v3.1.0`**（保留强约束护栏定位，服务当前挂载 DeepSeek 的 Claude Code 及共享技能根的其余 13 个 Agent）；
2. **改造本机全局规则中的「双大脑（taste / math）」段落**：将 `taste` 从「强制拦截所有视觉任务」改为「按需 + `/taste` 显式召唤优先」，规避长上下文下中小模型遗忘全局硬注入、同时不误伤常规 UI 修改；
3. **推进仓库向「双模式分层（Guardrail 护栏版 + Muse 灵感版）+ `/命令` 显式召唤优先」演进**（为 `v3.2.0` 奠基，让强模型 Claude / GPT / Gemini 在非 Antigravity 宿主下也能一键安装通用 `taste-muse`，并统一文档选型口径）。

---

## 二、独立核查纠偏表（防下层执行器按错前提踩坑）

| 类别 | 原始假设 / 常见误判 | 实测真相（本机与源码取证） | 对施工的硬约束 |
|---|---|---|---|
| **隐藏更深根因 #1（高危数据丢失雷）** | 直接跑 `bash deploy/install-claude-skill.sh` 即可安全升级 `~/.claude/skills/taste/` | `deploy/install-claude-skill.sh` 只备份了 `references/art-seeds.md`，**未备份 `references/ART-SEEDS-LOG.md`**；且本机 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md` 末尾含有一条 `2026-12-13` 本地独有实战风味日志（不在仓库中）！直接运行脚本会**静默覆盖并永久丢失该用户记录** | **M0 必须先修复 `deploy/install-claude-skill.sh` 增加 `ART-SEEDS-LOG.md` 备份，再执行安装，并把备份中的本地独有条目无损合回 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md`**；严禁把私人项目条目写入公开仓库 |
| **实锤成立（坏掉的旧副本）** | 本机 `~/.claude/skills/taste/` 只是版本略旧 | 实测停留在 `2026-10-22`：`SKILL.md` 仍调用已删除的 `python3 scripts/seed_brain.py match`，且 `profiles/taste.json` 与 `scripts/seed_brain.py` **均不存在**，当前检索命令执行必报错 | M0 升级后必须端到端实跑 `seedbrain match` 验通，退出码 `0` |
| **隐藏更深根因 #2（多端写入面扩大）** | 本机只有 `~/.claude/CLAUDE.md` 里写了「双大脑」强触发 | 实测扫描全机 9 份规则文件，**共有 5 份文件**含逐字相同的 `## 🎨🧮 双大脑（taste / math）` 强注入：`~/.claude/CLAUDE.md`、`~/AGENTS.md`、`~/.dsh/AGENTS.md`、`~/.zcode/AGENTS.md`、`~/.pi/agent/APPEND_SYSTEM.md`。而 `~/.gemini/GEMINI.md`、`~/.codex/AGENTS.md`、`~/.kimi-code/AGENTS.md` 均不含此段 | **M1 必须同步更新全部 5 份命中文件**，逐份备份，保持原 CRLF 无 BOM，绝不触碰 `~/.gemini/GEMINI.md`（紧逼 24,000 字节上限）与任何 `<!-- shipgate:begin -->` 托管区块 |
| **已核实拓扑（物理隔离）** | 担心升级 `~/.claude/skills/taste/` 会破坏刚装好的 Antigravity 专用版 | `~/.gemini/config/skills` 是指向 `~/.claude/skills` 的联接，但 Antigravity 专用版装在独立的 `~/.gemini/config/plugins/taste-muse/`，且内置 3 行解绑规则 `rules/AGENTS.md`；`~/.zcode/skills/taste` 也是指向 `~/.claude/skills/taste` 的联接 | 升级 `~/.claude/skills/taste/` 会一次同步覆盖 14 个共享 Agent（含 `zcode` / `dsh` / `pi` / `codex`），且与 Antigravity 插件零冲突 |
| **既有门禁与合规雷** | 新增 `deploy/muse/` 或 `tasks/CHG-*/` 可能破坏 `LICENSE` 分区或链接检查 | 实测 `scripts/check_integrity.py` 的 `LICENSE_ZONES["MIT"]` 已含 `deploy/*.sh`，`.md` 自动落 `CONTENT` 区；但 `scripts/check_assets.sh` 扫描全仓 `.md`/`.sh` 严禁本机绝对路径与用户名；`scripts/check_links.py` 扫描全仓 `.md` 相对链接 | 新增通用 Muse 脚本命名为 `deploy/install-muse-skill.sh`（自然落入 `deploy/*.sh` MIT 区，免改 `LICENSE`）；全部仓内文档一律使用 `~/` 相对路径，0 敏感信息 |
| **旧产物耦合雷** | 顺手把 `demos/index.html` 的文案也改成双模式 | `demos/index.html` 使用预裁剪的本地 `.woff2` 字体子集，改可见中文若不重跑 `build_fonts.py` 会变豆腐块，且涉及线上站重部署 | 本 CHG **明确豁免 `demos/**` 与 `references/**`**，只动部署脚本、模板、文档与方法论 |

---

## 三、根因与演进判断三分类

1. **真故障（立即修）**：本机 `~/.claude/skills/taste/` 缺 `profiles/taste.json` 且仍指向已废弃的 `seed_brain.py`；`deploy/install-claude-skill.sh` 重装时漏备份 `ART-SEEDS-LOG.md`。
2. **架构瓶颈（本轮重构）**：
   - 将**触发方式**（长上下文下全局强注入易遗忘 → 改为轻量提示 + `/taste` / `/taste-muse` 显式召唤优先）与**执行强度**（`Guardrail` 护栏面向中小/开源模型保下限 vs `Muse` 弹药库面向旗舰强模型拓上限）解耦；
   - 让 `Muse` 模式不再局限于 Antigravity 插件，而是成为跨 Claude Code / Codex / OpenClaw / 通用 Agent 的一等公民安装选项。
3. **设计行为 / 暂不动（明确豁免）**：
   - 保留 `taste`（Guardrail）作为默认护栏，服务 DeepSeek / GLM / 开源 harness；
   - 保留 `math` 在本机规则中的既有调用纪律不放松；
   - `demos/**`、`references/**`、`LICENSE`、`CITATION.cff`（暂不提前升 `v3.2.0` 版本号，留待 Phase 4 终审通过后再统一发版）。
