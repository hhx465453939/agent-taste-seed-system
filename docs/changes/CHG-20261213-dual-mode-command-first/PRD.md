# 产品需求文档（PRD）

- **变更编号**：`CHG-20261213-dual-mode-command-first`
- **版本**：v1
- **日期**：2026-12-13
- **关联总览**：[CHANGE.md](CHANGE.md) · [DIAGNOSIS-REPORT.md](DIAGNOSIS-REPORT.md)

---

## 一、问题陈述

1. **本机运行态故障**：当前 `~/.claude/skills/taste/` 仍为 `2026-10-22` 旧版，缺少 `profiles/taste.json` 且指向已移除的 `scripts/seed_brain.py`，导致挂载 DeepSeek 的 Claude Code / `dsh` / `pi` / `zcode` 等 14 个共享 Agent 执行美学检索必然失败；同时 `deploy/install-claude-skill.sh` 存在漏备份 `ART-SEEDS-LOG.md` 的缺陷，重装会覆盖本地新增风味日志。
2. **长上下文遗忘与过度约束矛盾**：
   - 在长上下文中依赖全局规则文件里的「强制自动触发」段落，对 DeepSeek / GLM 等模型仍容易因注意力稀释而遗忘调用，反而在日常常规 UI 改动时引入多余干扰；
   - 而在模型能力分化日益明显的当下，仓库此前把「强约束 6 步护栏」当成几乎所有非 Antigravity Agent 的唯一形态，缺少一套面向旗舰模型（原生 Claude / GPT / Gemini）的跨宿主通用轻约束模式（`Muse`）。

---

## 二、目标与非目标

### 目标（Goals）
- **G1（本机止损与保数）**：修复 `install-claude-skill.sh` 漏备份缺陷，把本机 `~/.claude/skills/taste/` 升至 `v3.1.0`，验通 `seedbrain match`，并 100% 保留本地 `2026-12-13` 独有风味日志条目。
- **G2（本机触发轻量化）**：将本机 5 份含「双大脑」段的全局规则文件中的 `taste` 触发规则改为「不强制拦截 + 优先 `/taste` 显式召唤」，同时保留 `math` 既有纪律且不破坏任何 ShipGate 托管区块与文件大小上限。
- **G3（仓库双模式演进）**：在开源仓库正式确立「**触发层（轻触发 / `/命令` 显式召唤优先）× 执行层（Guardrail 护栏版 `taste` vs Muse 灵感版 `taste-muse`）**」二维适配架构，提供跨宿主通用 `Muse` 模板与一键安装脚本，并双语同步部署文档、门面与方法论。

### 非目标（Non-Goals）
- 不修改 `references/` 种子库正文、不新增种子条目、不回流本机私人项目风味日志进公开仓库；
- 不修改 `demos/` 演示页 HTML、不重建字体子集、不重新部署线上落地页；
- 不修改 `LICENSE`、`CITATION.cff`、`AGENTS.md` 发版版本号，不在本 CHG 内执行 `git push` 或打 `v3.2.0` Release；
- 不修改 `~/.gemini/GEMINI.md` 或 Antigravity 独立插件 `~/.gemini/config/plugins/taste-muse/`。

---

## 三、用户故事（User Stories）

### US-01 · 本机共享 `taste` 无损升级至 `v3.1.0`
- **作为**在 Claude Code / `dsh` / `zcode` / `pi` 中挂载 DeepSeek 的开发者，
- **我希望**升级 `~/.claude/skills/taste/` 到 `v3.1.0` 并修复安装脚本的日志备份缺陷，
- **以便**全部 14 个共享 Agent 都能正常执行 `seedbrain match --profile profiles/taste.json`，且不会丢失我本地已记录的实战风味日志。

### US-02 · 本机全局规则 `taste` 触发轻量化（`/taste` 显式召唤优先）
- **作为**经常在长上下文中进行代码与界面混合开发的开发者，
- **我希望**把本机 5 份全局规则文件里的 `taste` 从「强制拦截所有视觉任务」改为「不强制拦截、优先用 `/taste` 显式召唤」，
- **以便**长上下文里由我自己按需一键唤醒护栏、平时小改 UI 不被流程打断，同时 `math` 纪律与 ShipGate 托管区块完好无损。

### US-03 · 仓库正式提供跨宿主 `Guardrail` + `Muse` 双模式与 `/命令` 优先指引
- **作为**同时使用开源中低模型（DeepSeek / GLM）与旗舰模型（Claude / GPT / Gemini）的开源仓库用户，
- **我希望**仓库提供通用的 `taste-muse` 模板与 `deploy/install-muse-skill.sh`（支持任意 skill 根目录、可与 `taste` 并存），并在所有部署文档、双语 README 与方法论中写清「按模型选 Guardrail 还是 Muse」以及「推荐 `/taste` / `/taste-muse` 显式触发」，
- **以便**我既能给弱模型装护栏保下限，又能在切回旗舰模型时零成本启用软性灵感库。

---

## 四、验收标准矩阵（DoR / DoD 与可执行 AC）

### DoR（就绪条件）
- [x] Phase 1 独立探查完成，确认 5 份规则文件清单与本地独有风味日志位置；
- [x] `SPEC.md` 已编写原子施工卡并通过 `shipgate spec check`。

### DoD（完成定义）
- [ ] M0–M4 全部完成，每个 Milestone 均有独立落盘证据 `evidence/M*-verification.md`；
- [ ] AC-1 至 AC-10 全部实测通过（退出码 `0`）；
- [ ] 仓库六道闸门 + `shipgate quality --changes` + `shipgate security --changes` 全绿；
- [ ] `TRACEABILITY.md` 实测记录回填完毕，产出 `RECEIPT.md`，无未提交脏文件与测试残留，**未执行 `git push`**，等待顶层独立终审。
