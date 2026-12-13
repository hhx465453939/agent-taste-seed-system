# 变更总览（CHANGE）

- **变更编号**：`CHG-20261213-dual-mode-command-first`
- **标题**：双模式分层（Guardrail + Muse）· `/命令` 显式召唤优先 · 本机共享 `taste` 升级与 5 端规则轻量化
- **状态**：已批准（用户于 2026-12-13 明确批准三项范围并指派 DeepSeek-Harness 落地开发与本机部署）
- **基线提交**：`main` @ `8126504`（`v3.1.0`）
- **关联文档**：[DIAGNOSIS-REPORT.md](DIAGNOSIS-REPORT.md) · [PRD.md](PRD.md) · [SPEC.md](SPEC.md) · [TRACEABILITY.md](TRACEABILITY.md) · [AGENT-RUNBOOK.md](AGENT-RUNBOOK.md)

---

## 一、一句话目标

把「美学大脑」拆清两个正交维度——**触发层默认轻量化（推荐 `/taste` / `/taste-muse` 显式召唤抗长上下文遗忘）**、**执行层按模型能力分两档（Guardrail 护栏保下限 + Muse 灵感拓上限）**——同时修复并升级本机共享 `taste` 至 `v3.1.0`（无损保留本地风味日志）及轻量化本机 5 份全局规则文件。

---

## 二、波次与并行依赖图

```text
M0（修 install-claude-skill.sh 日志备份 Bug + 升级本机 ~/.claude/skills/taste 至 v3.1.0 并合回本地日志）
 ├──► M1（本机运维：5 份全局规则文件「双大脑」段改为轻量 /taste 显式召唤）  ──┐  [M1 与 M2 文件域 0 重叠，可并行]
 └──► M2（仓库新增：deploy/muse/SKILL.md + deploy/install-muse-skill.sh）     ├──► M4（全仓六道闸门 + ShipGate 质量/安全闸 + 证据收口）
       └──► M3（仓库文档齐头并进：deploy/*.md + AGENT-INJECTION + 双语 METHODOLOGY/README + CHANGELOG）──┘
```

- **串行起手**：`M0` 先修脚本再装本机，杜绝日志覆盖事故。
- **可并行波次**：`M1`（仅改用户主目录下 5 份规则文件，仓库外）与 `M2`（仅新增仓库 `deploy/muse/` 与 `deploy/install-muse-skill.sh`）**零文件重叠**，可并行或顺序执行。
- **收口门禁**：`M4` 汇总所有证据与联合回归，**严禁 `git push` 或打 `v3.2.0` tag**，等待顶层独立终审。

---

## 三、多端同步矩阵（齐头并进核查表）

| 层面 | 本 CHG 是否改动 | 精确范围 / 免动理由 |
|---|---|---|
| **本机共享 Skill 层** | ✅ M0 | 升级 `~/.claude/skills/taste/` 至 `v3.1.0`（联接同步覆盖 `zcode`/`dsh`/`pi`/`codex` 等 14 个 Agent），无损合回 `2026-12-13` 本地独有风味日志 |
| **本机全局规则层** | ✅ M1 | 同步更新 5 份命中文件（`~/.claude/CLAUDE.md`、`~/AGENTS.md`、`~/.dsh/AGENTS.md`、`~/.zcode/AGENTS.md`、`~/.pi/agent/APPEND_SYSTEM.md`）；**豁免** `~/.gemini/GEMINI.md`（由 Antigravity `taste-muse` 独立插件管辖且逼近 24KB 上限） |
| **Antigravity 插件层** | ⏭️ 免动（只验回归） | 已于 `v3.1.0` 部署在 `~/.gemini/config/plugins/taste-muse/`，M0/M1/M4 仅核验其未被污染 |
| **仓库安装脚本与模板层** | ✅ M0 / M2 | 修复 `deploy/install-claude-skill.sh` 漏备份 `ART-SEEDS-LOG.md`；新增 `deploy/muse/SKILL.md` 与 `deploy/install-muse-skill.sh`（支持 `--target`） |
| **仓库部署手册层** | ✅ M3 | 同步 `deploy/claude-code.md`、`deploy/generic-agents.md`、`deploy/openclaw.md`、`deploy/antigravity.md`、`AGENT-INJECTION.md` |
| **仓库双语门面与方法论** | ✅ M3 | 同次提交同步 `README.md` / `README.zh-CN.md`、`docs/METHODOLOGY.md` / `docs/en/METHODOLOGY.md`、`CHANGELOG.md`（写入 `## 未发布`） |
| **种子库资产层（`references/`）** | ⏭️ 免动 | 不改任何种子正文或索引，免跑 `seedbrain build`；严禁将本机私人项目风味日志混入公开仓库 |
| **演示样本墙（`demos/`）** | ⏭️ 免动 | `demos/*.html` 依赖预裁剪 `.woff2` 字体子集与独立站点部署，改文案需重建字体子集，留待发版窗口另行评估 |
| **许可与发版元数据** | ⏭️ 免动 | 新增 `deploy/install-muse-skill.sh` 天然命中 `deploy/*.sh` MIT 区，不触碰 `LICENSE`；本次不升 `v3.2.0` 版本号 |

---

## 四、不可触碰红线

1. **零敏感泄露**：仓库内所有文件与 commit message 严禁出现真实用户名、本机绝对路径、内网 IP、凭据或私人项目名。
2. **零数据丢失**：覆写本机 `~/.claude/skills/taste/` 与 5 份规则文件前必须备份；本地独有风味日志必须完整保留。
3. **零托管区破坏**：严禁修改任何全局规则文件中的 `<!-- shipgate:begin ... -->` 区块与 `@AISLOP.md`，严禁触碰 `~/.gemini/GEMINI.md`。
4. **零越界提交**：严禁 `git add .` / `git add -A`；严禁 `git push`；严禁创建 tag 或 Release；严禁运行破坏性清理命令（`git reset --hard` / `git clean -f`）。
5. **六道闸门零放宽**：禁止为过 CI 修改或注释任何闸门断言脚本。
