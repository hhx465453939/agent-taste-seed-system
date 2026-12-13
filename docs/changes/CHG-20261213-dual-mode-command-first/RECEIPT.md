# 交付回执（RECEIPT）· CHG-20261213-dual-mode-command-first

- **变更编号**：`CHG-20261213-dual-mode-command-first`
- **分支**：`feat/chg-20261213-dual-mode-command-first`（从 `main@8126504` 切出）
- **执行器**：DeepSeek-Harness（`dsh`）主代理
- **执行期**：2026-12-13 23:40 → 2026-12-14（Asia/Shanghai）
- **状态**：M0–M4 全部 `done`，六道仓库闸门 + ShipGate 双闸全绿，**未 push、未打 tag、未迁移 `tasks/`**

---

## 一、提交清单（按里程碑）

| Milestone | 主题 | Commit SHA | 提交范围（显式白名单） |
|---|---|---|---|
| — | 登记工程契约（干净基座） | `0aba1db` | `tasks/CHG-20261213-dual-mode-command-first/` 下 7 份契约文件 |
| M0 | 修复 `install-claude-skill.sh` 日志备份缺陷 + 无损升级本机 `taste` | `64602a6` | `deploy/install-claude-skill.sh` |
| M2 | 新增跨宿主通用 Muse 模板与安装脚本 | `cb8707e` | `deploy/muse/SKILL.md`、`deploy/install-muse-skill.sh` |
| M3 | 双模式分层 + `/命令` 优先触发文档齐头并进 | `1fc41f9` | 10 份文档（4 手册 + AGENT-INJECTION + 双语 README + 双语 METHODOLOGY + CHANGELOG） |
| M1 | 本机 5 份全局规则文件轻量化 | **无仓库提交**（仓库外改动） | `~/.claude/CLAUDE.md`、`~/AGENTS.md`、`~/.dsh/AGENTS.md`、`~/.zcode/AGENTS.md`、`~/.pi/agent/APPEND_SYSTEM.md` |
| M4 | 联合回归 + 证据回填 + 回执 | `da9f755` | `TRACEABILITY.md`、`AGENT-RUNBOOK.md`、`RECEIPT.md`、`evidence/M0..M4-verification.md` |
| 收口补记 | M4 SHA 回填 / 证据脱敏 / 终态复跑补记 | `9af14db`、`9b84775`、`a6ac498` | 同上三份 + `evidence/M{0,2,4}-verification.md`（仅文档，无代码） |

> 提交纪律：全部使用 `git add -- <显式路径>`，无 `git add .` / `git add -A`；中文提交说明均写入 UTF-8 临时文件后 `git commit -F`；`main` 分支未被改动。

---

## 二、改动清单（12 个仓库文件 + 5 个本机文件）

**仓库新增（2）**
- `deploy/muse/SKILL.md` —— 跨宿主通用 Muse 模板（条件化触发、轻约束、四层反引号索引、在世创作者合规底线）
- `deploy/install-muse-skill.sh` —— 默认 `~/.claude/skills/taste-muse/`，支持 `--target <skill-root>` / `-h`，重装前双备份，不碰 `taste/`、不改全局规则

**仓库修改（10）**
- `deploy/install-claude-skill.sh`（M0 备份缺陷修复）
- `deploy/claude-code.md`、`deploy/generic-agents.md`、`deploy/openclaw.md`、`deploy/antigravity.md`
- `AGENT-INJECTION.md`、`CHANGELOG.md`、`README.md`、`README.zh-CN.md`
- `docs/METHODOLOGY.md`、`docs/en/METHODOLOGY.md`

**本机（仓库外，5）**
- `~/.claude/CLAUDE.md`、`~/AGENTS.md`、`~/.dsh/AGENTS.md`、`~/.zcode/AGENTS.md`、`~/.pi/agent/APPEND_SYSTEM.md`
- 全部先备份为 `<原路径>.bak-taste-soft-20261213-234755`

**未改动（红线守住）**
- `references/**`、`demos/**`、`LICENSE`、`CITATION.cff`、`AGENTS.md`、`~/.gemini/GEMINI.md`、`~/.gemini/config/plugins/taste-muse/**`
- 双语 README 顶部语言切换 badge 与 `v3.1.0` 行

---

## 三、本机部署验证结论

### 3.1 共享 `taste` 升级（14 个 Agent 同源）

| 项 | 结论 |
|---|---|
| `~/.claude/skills/taste/` 版本 | 已升至当前仓库 v3.1.0 结构（含 `profiles/taste.json` + 四层 `references/`） |
| `~/.zcode/skills/taste` | Junction → `~/.claude/skills/taste`，`profiles/taste.json` 可读 |
| 检索端到端 | `seedbrain match "科技感深色看板"` → `EXIT=0`，**扫描 374 粒** |
| 本地独有风味日志 | `- 2026-12-13 …` 条目已无损合回（36 行 / 4,512 B / UTF-8 无 BOM）；`.bak-20261213-234427` 留档 |
| 仓库种子库 | `git diff 8126504 -- references/` 为空，私人条目**未**入库 |
| Antigravity 插件 | `~/.gemini/config/plugins/taste-muse/` 零触碰（56 文件 / 584,599 B / 时间戳未变） |

### 3.2 本机 5 份全局规则文件

| 文件 | 字节 | 旧强触发句 | `/taste` | `Guardrail 护栏版` | ShipGate 托管区 | 区块外字节 |
|---|---|---|---|---|---|---|
| `~/.claude/CLAUDE.md` | 40,824 | 已移除 | ✅ | ✅ | 1/1 | 全等 |
| `~/AGENTS.md` | 34,514 | 已移除 | ✅ | ✅ | 本就无 | 全等 |
| `~/.dsh/AGENTS.md` | **41,515**（< 65,536） | 已移除 | ✅ | ✅ | 1/1 | 全等 |
| `~/.zcode/AGENTS.md` | 40,824 | 已移除 | ✅ | ✅ | 1/1 | 全等 |
| `~/.pi/agent/APPEND_SYSTEM.md` | 11,802 | 已移除 | ✅ | ✅ | 1/1 | 全等 |

`shipgate doctor` → `EXIT=0`，15 个 harness 产物与 manifest 一致，注入列全为 `v4`，无新增失败项。

### 3.3 双端共存

`~/.claude/skills/taste` 与 `~/.gemini/config/plugins/taste-muse/skills/taste-muse` 各自 `seedbrain match` 均 `EXIT=0`、均扫描 374 粒——两套并存互不干扰。

---

## 四、闸门与 ShipGate 实测结果

| 闸 | 命令 | 退出码 | 关键输出 |
|---|---|---|---|
| 契约 | `shipgate spec check` | `0` | 1 个变更契约成立 |
| 合规 | `scripts/check_assets.sh` | `0` | 资产扫描通过 |
| 完整性 | `scripts/check_integrity.py` | `0` | 7 项全 ✓（173 跟踪文件分区正确） |
| 链接 | `scripts/check_links.py` | `0` | 106 个文件相对链接全部有效 |
| 布局 | `demos/_src/qa_layout.py` | `0` | 13 页，0 页有问题 |
| 风格 | `demos/_src/qa_style.py` | `0` | 12 张，0 条基因纪律未通过 |
| 字体 | `demos/_src/check_font_licenses.py` | `0` | 30 个字体子集全部合规 |
| 质量 | `shipgate quality --changes` | `0` | score 100 ≥ 80，无 error 级发现 |
| 安全 | `shipgate security --changes` | `0` | 扫描 177 文件，0 error |

**越界核查**：`git diff 8126504..HEAD -- references/ demos/ LICENSE CITATION.cff AGENTS.md` → 空。
**敏感词核查**：真实用户名 / 用户绝对路径 / 内网 IP / 私钥标识 / 凭据前缀 / 本机私人项目风味日志名 → **全 0 命中**。

---

## 五、遗留与待顶层终审项（Phase 4）

1. **版本号未动**：`CITATION.cff` / 双语 README 首屏 / `CHANGELOG.md` / `AGENTS.md` 仍为 `v3.1.0`；`CHANGELOG.md` 已登记 `## 未发布`。是否发 `v3.2.0` 由顶层决定（五处同改 + 打 tag + Release）。
2. **`tasks/` 未归档**：按契约，`tasks/CHG-20261213-dual-mode-command-first/` 需在终审通过后由顶层迁入 `docs/changes/` 并更新 `docs/changes/README.md`。
3. **未 push**：分支仅在本地，等待顶层复核。
4. **建议的终审抽检点**：
   - `deploy/install-claude-skill.sh` 双备份段与 `deploy/install-muse-skill.sh` 的重装保护是否对称；
   - `deploy/muse/SKILL.md` 内是否 0 个 Markdown 相对链接（避免 `check_links.py` 误判）；
   - 5 份本机规则文件是否仅区块被替换（可用 `.bak-taste-soft-20261213-234755` 对比区块外字节）；
   - 双语 README 的「模式选型」小节是否信息量对等。
5. **既有非本 CHG 提示**：`shipgate doctor` 报 `Claude-BugHunter 上游有更新（de18e364 → 48b07c80）`，属施工前既有状态，本 CHG 未处理。

---

## 六、诚实声明

- 施工中曾出现两处自伤并已修复，均记录在对应证据文件：M1 首轮替换右边界越界吞掉 3 份文件的 `<!-- shipgate:begin v4 -->` 行（已从备份全量还原后重做，并加「区块外字节全等」断言）；M0 证据初次落盘含真实安装路径导致 `check_assets.sh` 红灯（已占位符化后复跑通过）。
- 本回执不含任何估算值：所有退出码、字节数、命中数均来自本轮实际命令输出。
