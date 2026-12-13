# M4 验收证据：跨里程碑联合回归、质量/安全过闸与收口

- **执行日期**：2026-12-14
- **环境**：`$env:PYTHONIOENCODING="utf-8"; $env:PYTHONUTF8="1"`；所有 `.sh` 经 `C:\Program Files\Git\bin\bash.exe`（Git Bash 5.2.37）
- **分支**：`feat/chg-20261213-dual-mode-command-first`
- **基线**：`main@8126504`
- **依赖前置**：`evidence/M0..M3-verification.md` 四份均已落盘

---

## 一、契约闸

```text
$ shipgate spec check
✔ [spec] 1 个变更契约成立（CHG-20261213-dual-mode-command-first）
EXIT=0
```

---

## 二、六道仓库闸门（全部退出码 0）

```text
$ & "C:\Program Files\Git\bin\bash.exe" scripts/check_assets.sh
资产扫描通过：仓库可安全公开发布。
EXIT=0

$ py scripts/check_integrity.py
1. 种子库条目数     ✓ code-genes 12 / moods 10 / chapters 25
2. 关键文件体积下限 ✓ art-seeds.md 89KB / TASTE.md 6KB / README.md 35KB
3. 分章免责头       ✓ 25 份
4. 许可与合规文件   ✓ 10 项齐备
5. 演示页与截图配对 ✓ 12 张 + 30 字体子集 + OFL 命名合规
6. 许可覆盖守卫     ✓ 173 个跟踪文件全部落在预期许可分区
7. LICENSE 与素材同步 ✓ 34263 字节 / 779 行
完整性检查通过。
EXIT=0

$ py scripts/check_links.py
✓ 106 个文件的相对链接全部有效
EXIT=0

$ py demos/_src/qa_layout.py
13 页，0 页有问题
EXIT=0

$ py demos/_src/qa_style.py
12 张，0 条基因纪律未通过
EXIT=0

$ py demos/_src/check_font_licenses.py
✓ 30 个字体子集全部合规：带 'AB' 前缀 · 无保留字体名残留 · 保留版权与 OFL 声明
EXIT=0
```

> `check_links.py` 扫描文件数随收口提交递增（每次都是当时实测值，非估算）：基线 104 → M2 后 105（+`deploy/muse/SKILL.md`）→ M4 收口提交 106（+证据与回执文档）→ **终态复跑 108**。各阶段均 0 断链。

### 终态复跑（`9b84775` 之后，工作区干净状态下再跑一遍）

```text
shipgate spec check                → EXIT=0
scripts/check_assets.sh            → EXIT=0（资产扫描通过）
scripts/check_integrity.py         → EXIT=0（完整性检查通过）
scripts/check_links.py             → EXIT=0（108 个文件相对链接全部有效）
demos/_src/qa_layout.py            → EXIT=0（13 页 0 问题）
demos/_src/qa_style.py             → EXIT=0（12 张 0 条未通过）
demos/_src/check_font_licenses.py  → EXIT=0（30 字体子集合规）
shipgate quality --changes         → EXIT=0（score 100）
```

该轮同时复跑敏感扫描：真实用户名 / 账户别名 / POSIX 用户路径前缀 / 私钥块标识 / 内网 IP 段 / 私人项目名 / 凭据前缀 **全部 0 命中**（此前一轮自命中来自本文件与 M0 证据里的字面量，已在 `9b84775` 脱敏）。

---

## 三、ShipGate 质量闸与安全闸

### 3.1 首轮（工作区已提交、仅剩未跟踪证据文件）

```text
$ shipgate quality --changes
✔ [quality] score 100 ≥ 80，无 error 级发现
EXIT=0

$ shipgate security --changes
✔ [security] 本地静态安全审计通过（secrets + aislop-security，扫描 177 文件，0 error）
EXIT=0
```

### 3.2 复轮（M4 的 TRACEABILITY / AGENT-RUNBOOK 已 `git add` 暂存，让两闸看到真实收口改动）

```text
$ shipgate quality --changes
✔ [quality] score 100 ≥ 80，无 error 级发现
EXIT=0

$ shipgate security --changes
✔ [security] 本地静态安全审计通过（secrets + aislop-security，扫描 177 文件，0 error）
EXIT=0
```

> 两轮结果一致，无 error 级发现，无任何绕过或断言放宽。

---

## 四、越界与敏感信息核查

### 4.1 越界目录（必须为空）

```text
$ git diff --stat 8126504..HEAD -- references/ demos/ LICENSE CITATION.cff AGENTS.md
（无输出）
EMPTY_OK
```

baseline → HEAD 全量改动文件清单（按白名单分组）：

| 提交 | 文件 |
|---|---|
| `0aba1db` | `tasks/CHG-20261213-dual-mode-command-first/` 下 7 份契约文件 |
| `64602a6` | `deploy/install-claude-skill.sh` |
| `cb8707e` | `deploy/muse/SKILL.md`、`deploy/install-muse-skill.sh` |
| `1fc41f9` | `AGENT-INJECTION.md`、`CHANGELOG.md`、`README.md`、`README.zh-CN.md`、`deploy/antigravity.md`、`deploy/claude-code.md`、`deploy/generic-agents.md`、`deploy/openclaw.md`、`docs/METHODOLOGY.md`、`docs/en/METHODOLOGY.md` |
| M4 收口 | `tasks/CHG-20261213-dual-mode-command-first/{TRACEABILITY.md,AGENT-RUNBOOK.md,RECEIPT.md,evidence/M0..M4-verification.md}` |

### 4.2 敏感词扫描（`git diff 8126504..HEAD`）

| 模式 | 命中数 |
|---|---|
| 本机与另一账户的真实用户名 | **0** |
| 本机用户目录别名 | **0** |
| 本机用户绝对路径（Windows 用户目录形式） | **0** |
| POSIX 形式用户目录（MSYS 与 Linux 两种 home 前缀） | **0** |
| 内网 / 公网 IP 段 | **0** |
| 私钥块标识 | **0** |
| 常见凭据前缀 | **0** |
| 本机私人项目风味日志名 | **0** |

> diff 中仅出现 `C:\Program Files\Git\bin\bash.exe`（通用工具路径，非用户路径），与 `check_assets.sh` 判定一致。

---

## 五、本机双端回归（真运行态）

```text
$ cd ~/.claude/skills/taste && seedbrain match "极简主义产品页" --profile profiles/taste.json
EXIT1=0
任务：极简主义产品页
扫描 374 粒 ｜ 命中 127 ｜ 跨层配额 chapter<=3 code-gene<=2 mood<=2

$ cd ~/.gemini/config/plugins/taste-muse/skills/taste-muse && seedbrain match "极简主义产品页" --profile profiles/taste.json
EXIT2=0
任务：极简主义产品页
扫描 374 粒 ｜ 命中 127 ｜ 跨层配额 chapter<=3 code-gene<=2 mood<=2
```

两端均退出码 0、均扫描到 374 粒——M0 升级的共享 `taste` 与既有 Antigravity 插件版**互不干扰、同时可用**。

---

## 六、收口状态

| 检查 | 结果 |
|---|---|
| `evidence/M{0,1,2,3,4}-verification.md` | 5/5 齐备 |
| `RECEIPT.md` | 已产出 |
| `git status -sb` | 干净（仅分支领先本地，未 push） |
| `git push` / `tag` / `docs/changes` 迁移 | **均未执行** |

---

## 七、AC 对照

| AC | 判据 | 结果 |
|---|---|---|
| AC-8 | 六道闸门全部退出码 0 | ✅ 六道全绿 |
| AC-9 | `shipgate spec check` 退出码 0 + 敏感词 0 命中 | ✅ `EXIT=0`；8 类模式全 0 |
| AC-10 | 5 份证据 + RECEIPT 齐备、`git status -sb` 干净、未 push | ✅ 满足 |
