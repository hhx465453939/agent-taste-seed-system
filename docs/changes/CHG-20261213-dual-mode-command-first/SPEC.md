---
change_id: CHG-20261213-dual-mode-command-first
version: 1
status: approved
prd_ref: PRD.md
supersedes: null
approved_by: user (2026-12-13 会话明确批准三项范围并指派 DeepSeek-Harness 执行开发与部署)
approved_at: 2026-12-13
---

# 工程契约与防呆施工规范（SPEC）

- **基线提交**：`main` @ `8126504`（`v3.1.0`）
- **关联文档**：[DIAGNOSIS-REPORT.md](DIAGNOSIS-REPORT.md) · [CHANGE.md](CHANGE.md) · [PRD.md](PRD.md) · [TRACEABILITY.md](TRACEABILITY.md) · [AGENT-RUNBOOK.md](AGENT-RUNBOOK.md)

---

## §〇、执行纪律（下层执行器必守）

1. **严格按 Milestone 推进**：`M0` → `M1` & `M2`（可并行或串行）→ `M3` → `M4`；每完成一个 M 立刻落盘 `evidence/M<n>-verification.md` 并更新 `TRACEABILITY.md` 与 `AGENT-RUNBOOK.md` 进度表。
2. **禁止猜改与越界**：严禁改动 `references/**`、`demos/**`、`LICENSE`、`CITATION.cff`、`~/.gemini/GEMINI.md`、`~/.gemini/config/plugins/taste-muse/**`；严禁把本地私人项目风味日志写入仓库。
3. **Windows 编码与 Shell 纪律**：
   - 运行 Python 脚本前先设 `$env:PYTHONIOENCODING="utf-8"; $env:PYTHONUTF8="1"`；
   - 运行 `.sh` 脚本必须显式调用 Git Bash（`& "C:\Program Files\Git\bin\bash.exe" ...`），禁止调用 WSL `bash`（会因 CRLF 误报语法错）；
   - 写中文 commit message 一律使用 UTF-8 临时文件 + `git commit -F <file>`（完事删临时文件），避免 PowerShell cp936 乱码。
4. **提交边界**：每个仓库内 Milestone（M0 / M2 / M3）独立小步 commit，**显式列文件路径 `git add -- <files>`**，严禁 `git add .` / `git add -A`；**全程禁止 `git push` 与打 tag**，留待顶层独立终审。
5. **遇阻即停**：若任何前置断言、备份或闸门与本 SPEC 不符，立即停手贴原始日志汇报，不准擅自放宽断言或绕过门禁。

---

## §一、架构裁决（ADR）

| ID | 裁决内容 | 理由与边界 |
|---|---|---|
| **ADR-01** | **双维度正交架构（触发层 × 执行层）** | 触发层与执行层解耦：① 触发层默认轻量化，推荐用户通过 `/taste` 或 `/taste-muse` 显式召唤（解决长上下文下中小模型遗忘全局强注入、同时避免常规 UI 改动被强流程打断）；② 执行层按模型能力分两档：`Guardrail`（`taste`，6 步强护栏，面向 DeepSeek / GLM / 开源 harness 保下限）与 `Muse`（`taste-muse`，按需艺术灵感弹药库，面向 Gemini / 原生 Claude / GPT 旗舰拓上限）。 |
| **ADR-02** | **通用 `Muse` 模板与 Antigravity 插件共存且分工清晰** | 新增跨宿主模板 `deploy/muse/SKILL.md` + `deploy/install-muse-skill.sh`（支持 `--target <skill-root>`，默认 `~/.claude/skills/taste-muse/`，与 `taste/` 物理并存互不覆盖，零全局规则修改）；既有 `deploy/antigravity/` 保留 Antigravity 原生插件结构（含 `plugin.json` 与 3 行解绑规则 `rules/AGENTS.md`，隔离共享联接）。 |
| **ADR-03** | **安装脚本双日志备份协议** | `deploy/install-claude-skill.sh` 与 `deploy/install-muse-skill.sh` 重装前均必须同时备份已存在的 `references/ART-SEEDS-LOG.md` 与 `references/art-seeds.md`（与 `deploy/install-antigravity-plugin.sh` 对齐）。 |
| **ADR-04** | **本机规则 5 端同步 + `GEMINI.md` 零侵入** | 本机含「双大脑」段落的 5 份规则文件同步改为轻量 `/taste` 显式召唤，保持 `math` 纪律不变、保持 CRLF 与 ShipGate 托管区块不变；`~/.gemini/GEMINI.md` 无此段且逼近 24KB 上限，严禁触碰。 |

---

## §二、8 类防呆避坑表

| 雷区 | 触发条件 | 强制防护措施 |
|---|---|---|
| **1. 本地风味日志丢失雷** | 直接重装 `~/.claude/skills/taste/` 会覆盖 `references/ART-SEEDS-LOG.md` 中的 `2026-12-13` 本地独有记录 | M0 先修脚本加备份，再安装，最后显式合回独有记录并断言该行存在 |
| **2. 私人信息泄漏到开源仓库雷** | 把本机用户名、绝对路径或私人项目日志名写进仓库或 commit | 仓库内一律用 `~/`，严禁将本地风味日志写入仓库，M4 跑 `check_assets.sh` + 敏感词 grep 确认 0 命中 |
| **3. WSL Bash CRLF 误报雷** | Windows 下直接跑 `bash scripts/check_assets.sh` 命中 WSL bash 报 `$'\r'` | 所有 `.sh` 均使用 Git Bash（`C:\Program Files\Git\bin\bash.exe`）执行；新增 `deploy/install-muse-skill.sh` 保持 LF 换行 |
| **4. 规则文件换行/超限/托管区损坏雷** | 编辑 5 份规则文件时破坏 CRLF、超 65,536 字节（`dsh`）或误改 `<!-- shipgate:begin -->` | 写前逐份备份，仅精确替换 `## 🎨🧮 双大脑（taste / math）` 区块，写后逐份核验字节数与托管区块 |
| **5. `check_links.py` 断链雷** | 模板 `deploy/muse/SKILL.md` 中若写成指向 `references/` 的 Markdown 相对链接会被判目标不存在 | 模板内引用种子库路径一律用反引号 `` `references/...` ``（与仓库根 `SKILL.md` 及 `deploy/antigravity/skills/taste-muse/SKILL.md` 一致） |
| **6. 双语门面漂移雷** | 只改 `README.zh-CN.md` 或 `docs/METHODOLOGY.md` 忘记同步英文版 | M3 必须在同一提交内同步 `README.md` ↔ `README.zh-CN.md`、`docs/METHODOLOGY.md` ↔ `docs/en/METHODOLOGY.md`，英文页链接中文 `deploy/*.md` 标注 `— *Chinese*` |
| **7. 测试临时目录残留雷** | M2 用临时目录演练 `install-muse-skill.sh --target` 后忘记删除 | 演练必须在系统临时目录进行，验收完立即删除，绝不在仓库内建临时测试目录 |
| **8. `LICENSE_ZONES` 错区雷** | 在 `deploy/` 子目录放 `.sh` 或使用未申报扩展名（如 `.ps1`） | 新增脚本只放 `deploy/install-muse-skill.sh`（匹配既有 `deploy/*.sh` MIT 区），不新建 `.ps1` 文件 |

---

## §三、原子 Milestone 施工卡（8 件套）

### Milestone M0：修复 `install-claude-skill.sh` 日志备份缺陷并无损升级本机共享 `taste`

1. **目标、依赖与并行属性**：`depends_on: []`；`parallel_safe_with: []`（先修脚本并保数升级本机，为后续奠基）。
2. **先写红测 / 基线取证**：
   - 运行基线断言证明当前缺陷存在：
     - `Select-String -Path deploy/install-claude-skill.sh -Pattern "ART-SEEDS-LOG"` 返回空（证实漏备份）；
     - `Test-Path "$env:USERPROFILE\.claude\skills\taste\profiles\taste.json"` 返回 `False`（证实本机缺失 profile）。
   - 记录当前 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md` 末尾本地独有条目（以 `- 2026-12-13` 开头）到内存/备份文件。
3. **多端精确修改清单**：
   - **仓库脚本层**：`deploy/install-claude-skill.sh`（锚点：第 17–22 行「重装保护」段，先 `grep -n "重装保护"` 定位）：
     - 使用统一时间戳 `STAMP="$(date +%Y%m%d-%H%M%S)"`；
     - 在保留原有 `art-seeds.md` 备份的同时，增加对 `$DST/references/ART-SEEDS-LOG.md` 的存在性检查与备份（`$DST/references/ART-SEEDS-LOG.md.bak-$STAMP`），参考 `deploy/install-antigravity-plugin.sh` 第 41–52 行。
   - **本机共享 Skill 层**：
     - 使用 Git Bash 执行 `& "C:\Program Files\Git\bin\bash.exe" deploy/install-claude-skill.sh`；
     - 比对刚生成的 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md.bak-*` 与新覆盖的 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md`，将仅存在于旧备份中的用户条目（以 `- 2026-12-13` 开头的本地实战记录）原样无损追加回 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md` 末尾（UTF-8 无 BOM）；
     - **严禁**将该私人条目写入仓库内 `references/ART-SEEDS-LOG.md`。
   - **免动端**：本 M 不改任何全局规则文件、不动 `deploy/antigravity/`、不动 `~/.gemini/config/plugins/taste-muse/`。
4. **必须同步迁移的旧测试清单**：无既有测试需迁移；确认 `scripts/check_integrity.py` 第 6 项许可分区仍通过。
5. **精确验证与过闸命令**：
   - `& "C:\Program Files\Git\bin\bash.exe" -n deploy/install-claude-skill.sh`（退出码 `0`）
   - 本机端到端验证：
     - 确认 `~/.claude/skills/taste/profiles/taste.json` 存在且 `~/.zcode/skills/taste/profiles/taste.json` 可读；
     - 确认 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md.bak-*` 已生成，且新 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md` 保留该 `- 2026-12-13` 条目；
     - 在 `~/.claude/skills/taste` 目录执行 `seedbrain match "科技感深色看板" --profile profiles/taste.json`（退出码 `0`，扫描 374 粒）；
     - 确认 `~/.gemini/config/plugins/taste-muse/skills/taste-muse/SKILL.md` 未受影响。
   - 仓内快检：`py scripts/check_integrity.py`（退出码 `0`）。
6. **显式 Git 提交白名单**：仅 `deploy/install-claude-skill.sh`；commit 标题建议 `fix(deploy): install-claude-skill.sh 重装前同步备份 ART-SEEDS-LOG.md`。
7. **运行态验真**：新开会话或子命令在 `~/.claude/skills/taste` 跑 `seedbrain match` 即可验真，无需重启服务。
8. **回滚方案与 TRAP**：
   - 回滚脚本：`git checkout -- deploy/install-claude-skill.sh`；回滚本机日志：从 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md.bak-*` 拷回。
   - **TRAP**：千万不要在未修脚本前就先运行安装脚本，否则会直接冲掉本地 `ART-SEEDS-LOG.md`！

---

### Milestone M1：本机 5 份全局规则文件「双大脑」段轻量化（`/taste` 显式召唤优先）

1. **目标、依赖与并行属性**：`depends_on: [M0]`；`parallel_safe_with: [M2]`（仅改仓库外的本机用户配置文件，与 M2 零重叠）。
2. **先写红测 / 基线取证**：
   - 核实 5 份目标文件均存在且当前包含字面串 `触发即调 skill，不许跳过直接产出`；
   - 记录 `~/.gemini/GEMINI.md` 当前 `LastWriteTime` 与 `Length`（用于事后证明 0 触碰）；
   - 记录 `~/.dsh/AGENTS.md` 当前字节数（上限 65,536）。
3. **多端精确修改清单**：
   - **本机 5 份目标文件**（逐份先备份为 `<原路径>.bak-taste-soft-<YYYYMMDD-HHMMSS>`）：
     1. `~/.claude/CLAUDE.md`
     2. `~/AGENTS.md`
     3. `~/.dsh/AGENTS.md`
     4. `~/.zcode/AGENTS.md`
     5. `~/.pi/agent/APPEND_SYSTEM.md`
   - **精确替换区块**：仅定位以 `## 🎨🧮 双大脑（taste / math）` 开头、至 `**红线**：不经 skill 直接输出「AI 味默认审美」（通用卡片/蓝紫渐变）或「默认直觉硬算」（跳过陷阱字段、不报误差棒）。` 结束的连续 12 行（锚点：`Select-String -Pattern "双大脑"`），将其逐字替换为以下内容（**保持原文件 CRLF 换行与 UTF-8 无 BOM，不得改动区块外的任何字节**）：

```markdown
## 🎨🧮 双大脑（taste / math）

本机已装两个领域决策 skill，种子库在 skill 内部 `references/`（**按需查询，禁止全文注入上下文**）：

- `~/.claude/skills/taste/` —— 美学大脑（Guardrail 护栏版）：24 章 250+ 艺术家 + 10 情绪档 + 12 代码基因卡 + 374 粒全景索引
- `~/.claude/skills/math/`  —— 数学大脑：178 工具 / 28 子类 + 12 场景档 + 13 模板代码卡

**调用策略**：
- **美学 / 视觉（`taste`）**：**不强制拦截所有视觉任务**；当用户显式输入 `/taste`、点名调用美学大脑/特定艺术流派，或执行需要高辨识度美学的海报/长图/PPT/落地页/生图提示词任务时调用（长上下文下优先以用户 `/taste` 显式召唤为准，避免遗忘与误伤常规 UI 修改）。
- **数学 / 定量（`math`）**：涉及数值·统计推断·优化·时序·信号·离散算法·符号推导·ML 数学·量化金融时调用 `math`，严禁跳过陷阱字段或不报误差棒。
```

   - **明确免动端**：
     - `~/.gemini/GEMINI.md`、`~/.gemini/config/plugins/user-rules-ext/rules/ext.md`、`~/.codex/AGENTS.md`、`~/.kimi-code/AGENTS.md`（均不含此段，禁止改动）；
     - 任何文件内的 `<!-- shipgate:begin ... -->` 托管区块与 `@AISLOP.md`。
4. **必须同步迁移的旧测试清单**：无；完成后跑 `shipgate doctor` 校验托管区块完整无损。
5. **精确验证与过闸命令**：
   - 对 5 份文件逐一断言：
     - 备份文件存在；
     - 不再命中 `触发即调 skill，不许跳过直接产出`；
     - 命中 `/taste` 且命中 `Guardrail 护栏版` 且保留 `math` 段落；
     - 除 `~/AGENTS.md` 外其余 4 份仍包含完整 `<!-- shipgate:begin` 与 `<!-- shipgate:end -->`；
     - `~/.dsh/AGENTS.md` 字节数 `< 65536`；
   - 断言 `~/.gemini/GEMINI.md` 的 `LastWriteTime` 与 `Length` 与基线一致；
   - 执行 `shipgate doctor`（确认无新增失败项，记录输出到 `evidence/M1-verification.md`）。
6. **显式 Git 提交白名单**：无（本 M 不修改任何仓库内跟踪文件）。
7. **运行态验真**：新会话读取对应规则文件即生效；备份文件留在同目录供随时回滚。
8. **回滚方案与 TRAP**：
   - 回滚：把 5 份 `.bak-taste-soft-*` 覆写回原文件即可。
   - **TRAP**：PowerShell `Set-Content` 在 5.1 默认写入 ANSI/BOM！必须用 `[System.IO.File]::WriteAllText($path, $text, [System.Text.UTF8Encoding]::new($false))` 显式写 UTF-8 无 BOM，并保留 `\r\n`！

---

### Milestone M2：仓库新增跨宿主通用 `Muse` 模板与安装脚本

1. **目标、依赖与并行属性**：`depends_on: [M0]`；`parallel_safe_with: [M1]`（仅新增仓库内 `deploy/muse/SKILL.md` 与 `deploy/install-muse-skill.sh`）。
2. **先写红测 / 基线取证**：
   - 确认 `deploy/muse/SKILL.md` 与 `deploy/install-muse-skill.sh` 当前不存在；
   - 参考现有 `deploy/antigravity/skills/taste-muse/SKILL.md` 与 `deploy/install-claude-skill.sh` 结构确保术语与风格一致。
3. **多端精确修改清单**：
   - **新增 `deploy/muse/SKILL.md`**（通用高智能模型按需灵感版，平台无关，UTF-8 LF）：
     - Frontmatter：`name: taste-muse`，`description` 明确说明这是面向旗舰强模型（Claude / GPT / Gemini 等）的按需艺术灵感弹药库（Muse 模式），**不强制拦截日常视觉任务**，条件化适用于 4 类场景（用户点名/显式 `/taste-muse`、多方案发散防撞车、初稿破局、精准生图关键词或 CSS 参考）；
     - 正文包含：① 与 `taste`（Guardrail 护栏版）的定位区别与双技能并存用法（`/taste` 走护栏，`/taste-muse` 走灵感）；② 4 类条件化触发场景 + 明确不必调用的场景；③ 轻约束原则（拆解取用、不硬卡 4 色/单圆角/6 步/必写风味日志、自由融合现代交互）；④ 四层相对路径索引表（全部用反引号 `` `references/...` ``，含 `seedbrain match "<需求>" --profile profiles/taste.json`）；⑤ 在世创作者合规底线。
     - **注意**：措辞保持跨宿主通用，不绑定 Antigravity 专属工具名；路径引用不写 Markdown 相对链接避免 `check_links.py` 报错。
   - **新增 `deploy/install-muse-skill.sh`**（MIT 许可区 `deploy/*.sh`，UTF-8 LF）：
     - 参数：默认 `TARGET_ROOT="${HOME}/.claude/skills"`（安装至 `$TARGET_ROOT/taste-muse/`），支持 `--target <skill-root>` 任意指定（如 `$HOME/.codex/skills` 或 `<workspace>/skills`），支持 `-h/--help`；
     - 校验 `$SRC/deploy/muse/SKILL.md` 与 `$SRC/references/art-seeds.md` 存在；
     - 重装保护：自动备份已存在的 `$DST/references/ART-SEEDS-LOG.md` 与 `$DST/references/art-seeds.md`；
     - 拷贝：`deploy/muse/SKILL.md` → `$DST/SKILL.md`、`profiles/*.json` → `$DST/profiles/`、`references/.` → `$DST/references/`（先清 `chapters/` `moods/` `code-genes/` 再覆盖，不碰兄弟目录 `$TARGET_ROOT/taste/`）；
     - 输出安装结构树，明确提示「未修改任何全局规则文件；日常通过 `/taste-muse` 按需召唤，可与强约束版 `/taste` 并存」。
   - **免动端**：本 M 不改 `deploy/antigravity/`、不改 `README*`（留给 M3）、不改 `LICENSE`。
4. **必须同步迁移的旧测试清单**：核实 `scripts/check_integrity.py` 第 6 项在 `git add -N` 后识别 `deploy/install-muse-skill.sh` 落 MIT 区、`deploy/muse/SKILL.md` 落 CONTENT 区。
5. **精确验证与过闸命令**：
   - `& "C:\Program Files\Git\bin\bash.exe" -n deploy/install-muse-skill.sh`（退出码 `0`）；
   - 隔离沙箱端到端演练（使用系统临时目录，绝不污染用户真实技能目录或仓库）：
     - `& "C:\Program Files\Git\bin\bash.exe" deploy/install-muse-skill.sh --target "$env:TEMP/taste-muse-smoke"`；
     - 断言 `SKILL.md`、`profiles/taste.json`、`references/art-seeds.md`、`references/SEED-INDEX.md`、`references/moods`、`references/code-genes`、`references/chapters` 全部存在；
     - 在 `$env:TEMP\taste-muse-smoke\taste-muse` 目录跑 `seedbrain match "巴洛克暗黑戏剧海报" --profile profiles/taste.json`（退出码 `0`）；
     - 测试完成后立即 `Remove-Item -Recurse -Force "$env:TEMP\taste-muse-smoke"` 清扫测试产物；
   - 仓内快检（含 `git add -N` 两个新文件）：`check_assets.sh` + `check_integrity.py` + `check_links.py`（均退出码 `0`）。
6. **显式 Git 提交白名单**：`deploy/muse/SKILL.md`、`deploy/install-muse-skill.sh`；commit 标题建议 `feat(deploy): 新增跨宿主通用 Muse 轻约束模板与安装脚本`。
7. **运行态验真**：沙箱安装 + `seedbrain match` 实测即为完整运行态验真。
8. **回滚方案与 TRAP**：
   - 回滚：删除这两个新增文件即可。
   - **TRAP**：严禁在演练时省略 `--target`，否则会把 `taste-muse` 装进用户真实的 `~/.claude/skills/`（虽然无害但未要求给 CC 装两套，保持用户真实目录整洁！）。

---

### Milestone M3：部署文档、双语门面与方法论齐头并进更新

1. **目标、依赖与并行属性**：`depends_on: [M2]`；`parallel_safe_with: [M1]`（仅修改仓库内文档）。
2. **先写红测 / 基线取证**：
   - 核查目标文档当前行号与双语对应结构（`README.md` vs `README.zh-CN.md`、`docs/METHODOLOGY.md` vs `docs/en/METHODOLOGY.md`）；
   - 确认所有修改遵守 `AGENTS.md §1`（双语链接分流、跨语言单语文件标 `— *Chinese*`、同一次提交双侧同步）。
3. **多端精确修改清单**：
   - **`deploy/claude-code.md`**：
     - 顶部补充「模式选型表」：`taste`（Guardrail 护栏版，推荐挂 DeepSeek / GLM 等模型）vs `taste-muse`（Muse 灵感版，推荐原生 Claude 旗舰模型），支持双技能并存并用 `/taste` / `/taste-muse` 点名切换；
     - 补充 `bash deploy/install-muse-skill.sh` 一键命令及 `ART-SEEDS-LOG.md` 自动备份说明；
     - 「第二步：薄注入片段」拆为「推荐：轻量 `/taste` 显式召唤版（抗长上下文遗忘、不打扰日常 UI 改动）」与「可选：强触发护栏版（始终拦截）」。
   - **`deploy/generic-agents.md` & `deploy/openclaw.md`**：
     - 各自补充「按模型选 Guardrail vs Muse」说明与 `bash deploy/install-muse-skill.sh --target <skill-root>` 路径；
     - 薄注入段增加「推荐长上下文与高智能模型改用 `/taste` / `/taste-muse` 显式召唤」指引。
   - **`deploy/antigravity.md`**：
     - 增补 1 小段说明与通用 `deploy/muse/` 的分工：Antigravity 因原生插件可隔离共享联接，走 `install-antigravity-plugin.sh`；Claude Code / Codex / OpenClaw 等使用旗舰模型时走 `install-muse-skill.sh`。
   - **`AGENT-INJECTION.md`**：
     - 新增「轻量按需版（`/taste` 显式召唤优先 · 抗长上下文遗忘）」注入片段，与原强约束注入片段并列；
     - 底部「部署说明」表补齐跨宿主 `Muse` 模式入口（指向 `deploy/install-muse-skill.sh` 与 `deploy/claude-code.md`）。
   - **`docs/METHODOLOGY.md` & `docs/en/METHODOLOGY.md`**（双语对等新增一节）：
     - 在现有「方法边界」之前新增一节「按模型能力分层：Guardrail（护栏）与 Muse（灵感）双模式 + `/命令` 显式召唤」/ `Model-Tiered Adaptation: Guardrail vs. Muse & Explicit Slash Invocation`，清晰阐述：触发方式与执行强度解耦、长上下文注意力稀释为什么需要 `/命令` 显式召唤、中小模型保下限 vs 旗舰模型拓上限的选型依据。
   - **`README.md` & `README.zh-CN.md`**（双语门面同一次提交同步！）：
     - 在部署区新增精炼的「模式选型：Guardrail 护栏版 vs Muse 灵感版（推荐 `/命令` 显式召唤）」小节（中英对等，不破坏顶部版本号 `v3.1.0` 与语言切换徽章）；
     - 手动部署表补齐 `Muse` 跨宿主安装脚本 `deploy/install-muse-skill.sh` 说明；
     - 核对英文 `README.md` 所有指向中文 `deploy/*.md` 的链接均带 `— *Chinese*`，英文门面链 `docs/en/METHODOLOGY.md`、中文门面链 `docs/METHODOLOGY.md`。
   - **`CHANGELOG.md`**：
     - 在 `## v3.1.0 · 2026-12-13` 上方新增 `## 未发布` 节，清晰登记本次 M0/M2/M3 全部用户可见变更（双模式分层、`/命令` 优先触发、`install-muse-skill.sh`、`install-claude-skill.sh` 日志备份修复）。
   - **明确免动端**：不改 `CITATION.cff`、`AGENTS.md`、顶部版本号 `v3.1.0`、`demos/**`、`references/**`、`LICENSE`。
4. **必须同步迁移的旧测试清单**：无；所有链接变动必须过 `scripts/check_links.py`。
5. **精确验证与过闸命令**：
   - `& "C:\Program Files\Git\bin\bash.exe" scripts/check_assets.sh`（退出码 `0`）
   - `py scripts/check_integrity.py`（退出码 `0`）
   - `py scripts/check_links.py`（退出码 `0`）
6. **显式 Git 提交白名单**：
   `AGENT-INJECTION.md`、`CHANGELOG.md`、`README.md`、`README.zh-CN.md`、`deploy/antigravity.md`、`deploy/claude-code.md`、`deploy/generic-agents.md`、`deploy/openclaw.md`、`docs/METHODOLOGY.md`、`docs/en/METHODOLOGY.md`；
   commit 标题建议 `docs(deploy): 确立 Guardrail/Muse 双模式分层与斜杠命令优先触发体系`。
7. **运行态验真**：全仓链接与双语对称性人工核对 + 脚本校验。
8. **回滚方案与 TRAP**：
   - 回滚：`git revert <M3-SHA>`。
   - **TRAP**：严禁在 `README.md` / `deploy/*.md` 里出现本机真实用户名或绝对路径，严禁修改双语 README 顶部的语言切换 badge 与 `v3.1.0` 行！

---

### Milestone M4：跨里程碑联合回归、质量/安全过闸与收口交付

1. **目标、依赖与并行属性**：`depends_on: [M1, M3]`；串行收尾。
2. **先写红测 / 基线取证**：核对 `M0`、`M1`、`M2`、`M3` 对应的 `evidence/M*-verification.md` 均已落盘。
3. **多端精确修改清单**：
   - 更新 `tasks/CHG-20261213-dual-mode-command-first/TRACEABILITY.md`（回填全部实测退出码、证据路径与 commit SHA）；
   - 更新 `tasks/CHG-20261213-dual-mode-command-first/AGENT-RUNBOOK.md` 进度表全部置为 `done`；
   - 产出 `tasks/CHG-20261213-dual-mode-command-first/RECEIPT.md`（汇总全部改动文件、commit SHA、本机部署验证结论、6 道闸门与 ShipGate 结果、待顶层终审项）。
4. **必须同步迁移的旧测试清单**：全量复跑仓库六道闸门（确认无任何历史断言被破坏）。
5. **精确验证与过闸命令**（必须全部退出码 `0` 并落盘至 `evidence/M4-verification.md`）：
   - `shipgate spec check`
   - `& "C:\Program Files\Git\bin\bash.exe" scripts/check_assets.sh`
   - `py scripts/check_integrity.py`
   - `py scripts/check_links.py`
   - `py demos/_src/qa_layout.py`
   - `py demos/_src/qa_style.py`
   - `py demos/_src/check_font_licenses.py`
   - `shipgate quality --changes` & `shipgate security --changes`（若有非代码文档误报需如实记录原始输出，严禁绕过或隐瞒）
   - 敏感词自查：`git diff 8126504..HEAD` 不含本机用户绝对路径、真实用户名、内网 IP、私钥标识或本机私人项目风味日志条目！
6. **显式 Git 提交白名单**：`tasks/CHG-20261213-dual-mode-command-first/` 下更新的 `TRACEABILITY.md`、`AGENT-RUNBOOK.md`、`RECEIPT.md`、`evidence/M*-verification.md`（**不 commit 任何临时 `.log` 或仓库外备份**；严禁 `git push`）。
7. **运行态验真**：复核 `git status -sb` 干净、本机 `seedbrain match` 在 `~/.claude/skills/taste` 与 `~/.gemini/config/plugins/taste-muse/skills/taste-muse` 均退出码 `0`。
8. **回滚方案与 TRAP**：
   - **TRAP**：收口前严禁擅自把 `tasks/CHG-20261213-dual-mode-command-first/` 移入 `docs/changes/`，也严禁 `git push` 或打 `v3.2.0` tag —— 这些全部留待顶层完成 Phase 4 独立防假绿终审后统一执行。

---

## §四、验收判据（Acceptance Criteria）

- **AC-1** `Select-String -Path deploy/install-claude-skill.sh -Pattern "ART-SEEDS-LOG"` 命中备份逻辑，且 `& "C:\Program Files\Git\bin\bash.exe" -n deploy/install-claude-skill.sh` 退出码 `0`。
- **AC-2** 本机 `~/.claude/skills/taste/profiles/taste.json` 与 `~/.zcode/skills/taste/profiles/taste.json` 均存在，且在 `~/.claude/skills/taste` 执行 `seedbrain match "科技感深色看板" --profile profiles/taste.json` 退出码 `0`（扫描 374 粒）。
- **AC-3** 本机 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md` 仍包含原 `2026-12-13` 本地独有实战记录且同目录留有 `.bak-*` 备份；同时仓库内 `references/ART-SEEDS-LOG.md` 未被混入私人记录（`git diff 8126504 -- references/` 为空）。
- **AC-4** 本机 5 份全局规则文件（`~/.claude/CLAUDE.md`、`~/AGENTS.md`、`~/.dsh/AGENTS.md`、`~/.zcode/AGENTS.md`、`~/.pi/agent/APPEND_SYSTEM.md`）均存在 `.bak-taste-soft-*` 备份、不再含 `触发即调 skill，不许跳过直接产出`、均含 `/taste` 与 `Guardrail 护栏版`、ShipGate 托管区块完整且 `~/.dsh/AGENTS.md` 字节数 `< 65536`。
- **AC-5** `~/.gemini/GEMINI.md` 与 `~/.gemini/config/plugins/taste-muse/` 未被触碰（修改时间与内容 0 变化），`shipgate doctor` 无新增错误。
- **AC-6** `deploy/muse/SKILL.md` 与 `deploy/install-muse-skill.sh` 存在，`& "C:\Program Files\Git\bin\bash.exe" -n deploy/install-muse-skill.sh` 退出码 `0`，且 `--target <temp>` 沙箱安装 + `seedbrain match` 退出码 `0`（事后临时目录已删除）。
- **AC-7** 双语门面（`README.md` / `README.zh-CN.md`）、双语方法论（`docs/METHODOLOGY.md` / `docs/en/METHODOLOGY.md`）、四份部署手册（`deploy/{claude-code,generic-agents,openclaw,antigravity}.md`）、`AGENT-INJECTION.md` 与 `CHANGELOG.md` 均已同步双模式与 `/命令` 优先口径。
- **AC-8** 仓库六道闸门全部退出码 `0`：`check_assets.sh`、`check_integrity.py`、`check_links.py`、`qa_layout.py`、`qa_style.py`、`check_font_licenses.py`。
- **AC-9** `shipgate spec check` 退出码 `0`，且 `git diff 8126504..HEAD` 敏感词扫描（本机路径/用户名/IP/私钥/私人项目名）为 `0` 命中。
- **AC-10** `tasks/CHG-20261213-dual-mode-command-first/evidence/M{0,1,2,3,4}-verification.md` 与 `RECEIPT.md` 全部齐备，`git status -sb` 干净，且未执行 `git push`。

---

## §五、终审与归档路径（顶层执行，下层勿动）

1. 顶层（Antigravity）收到 `RECEIPT.md` 后，执行 Phase 4 独立防假绿终审（复跑联合回归 + 抽查 5 份规则文件与脚本源码 + 确认无敏感信息）；
2. 终审通过后，由顶层将本 CHG 归档至 `docs/changes/CHG-20261213-dual-mode-command-first/`（并更新 `docs/changes/README.md`），按用户确认决定是否推送并发布 `v3.2.0`。
