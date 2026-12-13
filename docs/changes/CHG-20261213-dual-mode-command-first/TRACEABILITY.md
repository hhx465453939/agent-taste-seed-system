# 需求追溯与验收证据矩阵（TRACEABILITY）

- **变更编号**：`CHG-20261213-dual-mode-command-first`
- **关联契约**：[PRD.md](PRD.md) · [SPEC.md](SPEC.md)
- **执行分支**：`feat/chg-20261213-dual-mode-command-first`（基线 `main@8126504`）
- **执行器**：DeepSeek-Harness（`dsh`）主代理串行执行 M0 → M1/M2 → M3 → M4

---

## 一、追溯映射表（US → ADR → M → AC）

| User Story | ADR | Milestone | 验收判据 | 精确验收命令 / 检查方式 | 当前状态 | 实测证据路径 | Commit SHA |
|---|---|---|---|---|---|---|---|
| US-01 | ADR-03 | M0 | AC-1 | `bash -n deploy/install-claude-skill.sh` + 命中 `ART-SEEDS-LOG` 备份逻辑 | **PASS**（`BASH_N_EXIT=0`；命中第 19–23 行双备份） | `evidence/M0-verification.md` | `64602a6` |
| US-01 | ADR-03 | M0 | AC-2 | `~/.claude/skills/taste` 与 `~/.zcode/skills/taste` 含 `profiles/taste.json` + `seedbrain match` 退出码 `0` | **PASS**（两端 `True`；`EXIT=0`，扫描 374 粒） | `evidence/M0-verification.md` | `64602a6` |
| US-01 | ADR-03 | M0 | AC-3 | 本机 `ART-SEEDS-LOG.md` 保留 `- 2026-12-13` 独有行与 `.bak-*`；`git diff 8126504 -- references/` 为空 | **PASS**（36 行含该条目；`.bak-20261213-234427`；仓库 diff 为空） | `evidence/M0-verification.md` | `64602a6` |
| US-02 | ADR-01 / ADR-04 | M1 | AC-4 | 5 份本机规则文件均有 `.bak-taste-soft-*`、含 `/taste`、无旧强触发句、托管区完整、`dsh` < 65,536B | **PASS**（5/5 全项；`~/.dsh/AGENTS.md` 41,515 B；区块外字节全等 `True`） | `evidence/M1-verification.md` | N/A（仓库外） |
| US-02 | ADR-04 | M1 | AC-5 | `~/.gemini/GEMINI.md` 与 `~/.gemini/config/plugins/taste-muse/` 0 变化 + `shipgate doctor` 无新增报错 | **PASS**（23,024 B / 2026-12-05 21:09:00 未变；muse 插件 56 文件时间戳未变；`DOCTOR_EXIT=0`，注入全 `v4`） | `evidence/M1-verification.md` | N/A（仓库外） |
| US-03 | ADR-01 / ADR-02 | M2 | AC-6 | `deploy/muse/SKILL.md` & `deploy/install-muse-skill.sh` 语法/沙箱安装/`seedbrain match` 全过且临时目录已清 | **PASS**（`BASH_N_EXIT=0`；`SMOKE_INSTALL_EXIT=0`；沙箱 `seedbrain` `EXIT=0`；`SMOKE_REMOVED=True`） | `evidence/M2-verification.md` | `cb8707e` |
| US-03 | ADR-01 / ADR-02 | M3 | AC-7 | 双语 README / 双语 METHODOLOGY / 4 份 deploy 手册 / AGENT-INJECTION / CHANGELOG 全部同步且无断链 | **PASS**（10 文件 202 insert / 12 delete；`check_links.py` `EXIT=0`，105 文件；英文页 `— *Chinese*` 缺失 0 条） | `evidence/M3-verification.md` | `1fc41f9` |
| US-01..03 | ADR-01..04 | M4 | AC-8 | 六道闸门全绿（`check_assets` / `check_integrity` / `check_links` / `qa_layout` / `qa_style` / `check_font_licenses`） | **PASS**（六道全 `EXIT=0`；13 页 0 问题 / 12 张 0 条未通过 / 30 字体子集合规） | `evidence/M4-verification.md` | `da9f755` |
| US-01..03 | ADR-01..04 | M4 | AC-9 | `shipgate spec check` 退出码 `0` + `git diff 8126504..HEAD` 敏感词 0 命中 | **PASS**（`spec` `EXIT=0`；username/用户路径/内网 IP/私钥/私人项目名 全部 0 命中） | `evidence/M4-verification.md` | M4 收口提交（同上） |
| US-01..03 | ADR-01..04 | M4 | AC-10 | `evidence/M{0..4}-verification.md` + `RECEIPT.md` 齐备、`git status -sb` 干净、未 `git push` | **PASS**（5 份证据 + RECEIPT 齐备；`git status -sb` 干净；全程未 push / 未打 tag） | `RECEIPT.md` | M4 收口提交（同上） |

---

## 二、验收执行记录（命令 · 退出码 · 关键输出 · Commit）

1. **2026-12-13 · M0 · `deploy/install-claude-skill.sh`**
   - `bash -n deploy/install-claude-skill.sh` → `EXIT=0`
   - `bash deploy/install-claude-skill.sh` → `EXIT=0`（生成 `ART-SEEDS-LOG.md.bak-20261213-234427` 与 `art-seeds.md.bak-20261213-234427`）
   - `cd ~/.claude/skills/taste && seedbrain match "科技感深色看板" --profile profiles/taste.json` → `EXIT=0`（扫描 374 粒，命中 2）
   - `py scripts/check_integrity.py` → `EXIT=0`
   - Commit：`64602a6`

2. **2026-12-13 · M1 · 本机 5 份全局规则文件**
   - 备份戳 `20261213-234755`，5 份 `.bak-taste-soft-*` 全部生成
   - 逐份断言：旧强触发句消失 / 含 `/taste` / 含 `Guardrail 护栏版` / `math` 段保留 / 区块外字节全等 `True` / 无 BOM
   - `~/.dsh/AGENTS.md` 41,515 B < 65,536 B
   - `shipgate doctor` → `DOCTOR_EXIT=0`（15 个 harness 产物一致，注入 `v4`）
   - Commit：无（仓库外）

3. **2026-12-13 · M2 · 新增 Muse 模板与安装脚本**
   - `bash -n deploy/install-muse-skill.sh` → `EXIT=0`
   - `bash deploy/install-muse-skill.sh --target "$env:TEMP/taste-muse-smoke"` → `EXIT=0`
   - 沙箱 `seedbrain match "巴洛克暗黑戏剧海报"` → `EXIT=0`（374 粒，命中 27）
   - 临时目录已删：`SMOKE_REMOVED=True`
   - `check_assets.sh` / `check_integrity.py`（173 跟踪文件）/ `check_links.py`（104 文件）→ 全 `EXIT=0`
   - Commit：`cb8707e`

4. **2026-12-14 · M3 · 10 份文档齐头并进**
   - `check_assets.sh` → `EXIT=0`；`check_integrity.py` → `EXIT=0`；`check_links.py` → `EXIT=0`（105 文件）
   - Commit：`1fc41f9`

5. **2026-12-14 · M4 · 联合回归**（原始输出见 `evidence/M4-verification.md`）
   - `shipgate spec check` → `EXIT=0`
   - `scripts/check_assets.sh` → `EXIT=0`
   - `scripts/check_integrity.py` → `EXIT=0`
   - `scripts/check_links.py` → `EXIT=0`（106 文件）
   - `demos/_src/qa_layout.py` → `EXIT=0`（13 页 0 问题）
   - `demos/_src/qa_style.py` → `EXIT=0`（12 张 0 条未通过）
   - `demos/_src/check_font_licenses.py` → `EXIT=0`（30 字体子集合规）
   - `shipgate quality --changes` → `EXIT=0`（score 100）
   - `shipgate security --changes` → `EXIT=0`（177 文件，0 error）
   - 越界 diff（`references/ demos/ LICENSE CITATION.cff AGENTS.md`）→ 空
   - 敏感词扫描（用户名 / 用户路径 / 内网 IP / 私钥 / 私人项目名）→ 全 0 命中
   - 本机双端回归：`~/.claude/skills/taste` `EXIT1=0`、`~/.gemini/config/plugins/taste-muse/skills/taste-muse` `EXIT2=0`，均扫描 374 粒
   - Commit：M4 收口提交（SHA 见 `RECEIPT.md`）
