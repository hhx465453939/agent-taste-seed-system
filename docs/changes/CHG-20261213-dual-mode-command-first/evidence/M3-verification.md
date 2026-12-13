# M3 验收证据：部署文档、双语门面与方法论齐头并进更新

- **执行日期**：2026-12-13 / 2026-12-14（跨零点）
- **依赖**：M2（`cb8707e`）已通过
- **改动文件**：10 个（与 SPEC M3 §6 白名单一字不差）

| 文件 | 插入 | 删除 |
|---|---|---|
| `AGENT-INJECTION.md` | 17 | 0 |
| `CHANGELOG.md` | 12 | 0 |
| `README.md` | 22 | 3 |
| `README.zh-CN.md` | 16 | 0 |
| `deploy/antigravity.md` | 11 | 0 |
| `deploy/claude-code.md` | 46 | 3 |
| `deploy/generic-agents.md` | 26 | 1 |
| `deploy/openclaw.md` | 14 | 1 |
| `docs/METHODOLOGY.md` | 25 | 2 |
| `docs/en/METHODOLOGY.md` | 25 | 2 |
| **合计** | **202** | **12** |

（原始输出见 `git diff --stat`，此处转成表格以便阅读。）

---

## 一、逐文件落地明细

| # | 文件 | 落地内容 |
|---|---|---|
| 1 | `deploy/claude-code.md` | 新增「模式选型：`taste`（Guardrail）vs `taste-muse`（Muse）」5 维对比表 + 并存三条；方式 A 补 `install-muse-skill.sh` 一键命令与双日志备份说明；「第二步：薄注入片段」拆为**推荐：轻量 `/taste` 显式召唤版**与**可选：强触发护栏版**；风味日志节补 `ART-SEEDS-LOG.md.bak-*` |
| 2 | `deploy/generic-agents.md` | 新增「按模型选模式」表 + `install-muse-skill.sh --target <skill-root>` 两条示例（Codex / OpenClaw）；情形 A 第 3 步补「长上下文与旗舰模型推荐改用 `/taste` / `/taste-muse` 显式召唤」 |
| 3 | `deploy/openclaw.md` | 新增「按模型选模式」小节 + `--target <workspace>/skills` 命令；注入提示词步骤补显式召唤指引 |
| 4 | `deploy/antigravity.md` | 新增「与通用 `deploy/muse/` 的分工」表：Antigravity 原生插件（隔离共享联接）vs 通用 Muse（跨宿主旗舰模型），并说明共用同一套 `references/` 与 `profiles/taste.json` |
| 5 | `AGENT-INJECTION.md` | 新增「轻量按需版注入片段（`/taste` 显式召唤优先 · 抗长上下文遗忘）」整段（与原强触发版并列）；底部部署表补「Claude Code / Codex / OpenClaw 等（旗舰模型 · Muse 灵感版，跨宿主）」一行 |
| 6 | `docs/METHODOLOGY.md` | 新增「七、按模型能力分层：Guardrail（护栏）与 Muse（灵感）双模式 + `/命令` 显式召唤」（触发层 × 执行层正交表 + 为何斜杠命令是强信号 + 怎么选）；原七/八顺延为八/九 |
| 7 | `docs/en/METHODOLOGY.md` | 英文对等新增「7. Model-Tiered Adaptation: Guardrail vs. Muse, and Explicit Slash Invocation」；原 7/8 顺延为 8/9（章节编号两侧一一对应） |
| 8 | `README.md` | 部署区新增「🧭 Mode selection: Guardrail vs. Muse (prefer explicit slash commands)」；手动部署表补「Any agent (Muse mode, flagship models)」行；`deploy/generic-agents.md` 三条链接补齐 `— *Chinese*`；**顶部 `v3.1.0` 行与语言切换 badge 未动** |
| 9 | `README.zh-CN.md` | 同一次提交内双语对等：新增「🧭 模式选型」小节 + 手动部署表补「任意 Agent（Muse 灵感版 · 旗舰模型）」行；**顶部 `v3.1.0` 行与 badge 未动** |
| 10 | `CHANGELOG.md` | 在 `## v3.1.0 · 2026-12-13` **上方**新增 `## 未发布`，登记 M0 安装脚本修复 + M2 新模板/脚本 + M3 文档齐头并进（版本号未提前改成 v3.2.0） |

### 双语对称性核对

- 双语章节号：中文「七」↔ 英文「7」；中文「八」↔ 英文「8」；中文「九」↔ 英文「9」，一一对应。
- 英文页所有指向中文 `deploy/*.md` 的链接均带 `— *Chinese*`（实测脚本扫描：0 条缺失）。
- 英文门面链 `docs/en/METHODOLOGY.md` / 中文门面链 `docs/METHODOLOGY.md` 各自分流，未串版。

```text
$ Select-String -Path README.md -Pattern "\]\(deploy/" | Where-Object { $_.Line -notmatch '\*Chinese\*' }
（无输出 → 0 条缺失）

$ Select-String -Path README.md,README.zh-CN.md -Pattern "v3\.1\.0"
README.md:23: <sub>**v3.1.0** · 2026-12-13 · …</sub>
README.zh-CN.md:23: <sub>**v3.1.0** · 2026-12-13 · …</sub>
（首屏版本号行原样保留，未提前升 v3.2.0）
```

---

## 二、三道闸门（全部实测退出码 0）

```text
$ & "C:\Program Files\Git\bin\bash.exe" scripts/check_assets.sh
资产扫描通过：仓库可安全公开发布。
ASSETS_EXIT=0

$ py scripts/check_integrity.py
完整性检查通过。
INTEGRITY_EXIT=0

$ py scripts/check_links.py
✓ 105 个文件的相对链接全部有效
LINKS_EXIT=0
```

> 链接数由 104 → 105：新增 `deploy/muse/SKILL.md` 后纳入扫描的 Markdown 文件数 +1，未出现断链。

---

## 三、免动端确认

| 项 | 状态 |
|---|---|
| `CITATION.cff` | 未改动（`git diff --stat` 无此文件） |
| `AGENTS.md` | 未改动 |
| `demos/**`、`references/**`、`LICENSE` | 未改动 |
| 双语 README 顶部语言切换 badge（各 2 行） | 位置与内容未动 |
| 版本号 `v3.1.0` | 未提前改成 `v3.2.0` |

---

## 四、AC 对照

| AC | 判据 | 结果 |
|---|---|---|
| AC-7 | 双语 README / 双语 METHODOLOGY / 4 份 deploy 手册 / AGENT-INJECTION / CHANGELOG 全部同步且无断链 | ✅ 10 文件全量落地；`check_links.py` 退出码 0 |

---

## 五、回滚方式

```bash
git revert <M3-SHA>
```
