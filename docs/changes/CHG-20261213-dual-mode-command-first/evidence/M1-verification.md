# M1 验收证据：本机 5 份全局规则文件「双大脑」段轻量化（`/taste` 显式召唤优先）

- **执行日期**：2026-12-13
- **依赖**：M0（`64602a6`）已通过
- **仓库提交**：**无**（本 M 只改仓库外用户主目录文件，符合 SPEC M1 §6）
- **备份戳**：`20261213-234755`（5 份文件统一同一时间戳）

---

## 一、基线取证（改动前）

| 文件 | 字节 | BOM | CRLF/LF | 含 `触发即调 skill，不许跳过直接产出` | 区块行数 |
|---|---|---|---|---|---|
| `~/.claude/CLAUDE.md` | 40,736 | 无 | 527 / 532 | ✅ | 12 行（416–427） |
| `~/AGENTS.md` | 34,417 | 无 | 434 / 434 | ✅ | 12 行（422–433） |
| `~/.dsh/AGENTS.md` | 41,418 | 无 | 536 / 536 | ✅ | 12 行（422–433） |
| `~/.zcode/AGENTS.md` | 40,736 | 无 | 527 / 532 | ✅ | 12 行（416–427） |
| `~/.pi/agent/APPEND_SYSTEM.md` | 11,714 | 无 | 135 / 138 | ✅ | 12 行（24–35） |

（注：三份文件存在零星孤立 `LF`，区块本身以 `LF` 收尾，另两份以 `CRLF` 收尾——已分别按各自原始终止符重建，未做全局换行归一化。）

未动端基线：

| 项 | 基线值 |
|---|---|
| `~/.gemini/GEMINI.md` | 23,024 B；`LastWriteTime = 2026/12/5 21:09:00` |
| `~/.gemini/config/plugins/user-rules-ext/rules/ext.md` | 13,628 B；`LastWriteTime = 2026/12/5 17:35:14` |
| `~/.gemini/config/plugins/taste-muse/`（递归） | 56 个文件 / 584,599 B；目录 `LastWriteTime = 2026/12/13 23:04:34` |
| `~/.dsh/AGENTS.md` 上限 | 65,536 B |

---

## 二、精确替换内容

仅替换以 `## 🎨🧮 双大脑（taste / math）` 开头、至 `**红线**：不经 skill 直接输出…不报误差棒）。` 结束的**连续 12 行**，替换为 SPEC M1 定稿的 10 行轻量版：

```markdown
## 🎨🧮 双大脑（taste / math）

本机已装两个领域决策 skill，种子库在 skill 内部 `references/`（**按需查询，禁止全文注入上下文**）：

- `~/.claude/skills/taste/` —— 美学大脑（Guardrail 护栏版）：24 章 250+ 艺术家 + 10 情绪档 + 12 代码基因卡 + 374 粒全景索引
- `~/.claude/skills/math/`  —— 数学大脑：178 工具 / 28 子类 + 12 场景档 + 13 模板代码卡

**调用策略**：
- **美学 / 视觉（`taste`）**：**不强制拦截所有视觉任务**；当用户显式输入 `/taste`、点名调用美学大脑/特定艺术流派，或执行需要高辨识度美学的海报/长图/PPT/落地页/生图提示词任务时调用（长上下文下优先以用户 `/taste` 显式召唤为准，避免遗忘与误伤常规 UI 修改）。
- **数学 / 定量（`math`）**：涉及数值·统计推断·优化·时序·信号·离散算法·符号推导·ML 数学·量化金融时调用 `math`，严禁跳过陷阱字段或不报误差棒。
```

- 写入方式：`[System.IO.File]::WriteAllText($p, $text, [System.Text.UTF8Encoding]::new($false))`（UTF-8 无 BOM），**未使用 `Set-Content`**。
- 终止符策略：读取区块自身末尾终止符（`CRLF` / `LF`），按同一终止符重建新区块并保留末尾终止符——因此区块后的空行与 `<!-- shipgate:begin v4 -->` 行字节位置不变。

---

## 三、施工过程中的一次自查与纠偏（如实记录）

首轮替换用「红线行之后第一个 `CRLF`」作为区块右边界。实测发现 `~/.claude/CLAUDE.md`、`~/.zcode/AGENTS.md`、`~/.pi/agent/APPEND_SYSTEM.md` 三份文件的红线行以**孤立 `LF`** 收尾，导致右边界越界吞掉了其后的 `<!-- shipgate:begin v4 -->` 行（`shipgate:begin` 计数 1 → 0）。

- **未放行该状态**：立即用同戳 `.bak-taste-soft-20261213-234755` 全量还原 5 份文件（`RESTORED` × 5），改用「红线行自身 `\n` 之后」为右边界重新施工。
- 纠偏后逐份做**区块外字节全等断言**（见下表 `prefixIdentical` / `suffixIdentical` 均为 `True`），`shipgate:begin/end` 计数与备份完全一致。

---

## 四、验收断言（全部实测）

| 文件 | 备份存在 | 旧强触发句已消失 | 含 `/taste` | 含 `Guardrail 护栏版` | `math` 段保留 | 区块前字节全等 | 区块后字节全等 | `shipgate:begin/end` | 字节 | BOM |
|---|---|---|---|---|---|---|---|---|---|---|
| `~/.claude/CLAUDE.md` | ✅ | ✅ | ✅ | ✅ | ✅ | True (17,756) | True (4,915) | 1/1（备份 1/1） | 40,824 | 无 |
| `~/AGENTS.md` | ✅ | ✅ | ✅ | ✅ | ✅ | True (18,030) | True (0) | 0/0（备份 0/0，本就无托管区） | 34,514 | 无 |
| `~/.dsh/AGENTS.md` | ✅ | ✅ | ✅ | ✅ | ✅ | True (18,030) | True (4,905) | 1/1（备份 1/1） | **41,515（< 65,536）** | 无 |
| `~/.zcode/AGENTS.md` | ✅ | ✅ | ✅ | ✅ | ✅ | True (17,756) | True (4,915) | 1/1（备份 1/1） | 40,824 | 无 |
| `~/.pi/agent/APPEND_SYSTEM.md` | ✅ | ✅ | ✅ | ✅ | ✅ | True (1,792) | True (4,903) | 1/1（备份 1/1） | 11,802 | 无 |

> `@AISLOP.md` 引用：CLAUDE.md / zcode AGENTS.md 保留（True/True），其余本就无（False/False），未增删。

### 免动端零变化

| 项 | 施工后实测 | 结论 |
|---|---|---|
| `~/.gemini/GEMINI.md` | 23,024 B；`LastWriteTime = 2026/12/5 21:09:00` | ✅ 与基线完全一致（早于本次施工 8 天） |
| `~/.gemini/config/plugins/user-rules-ext/rules/ext.md` | 13,628 B；`LastWriteTime = 2026/12/5 17:35:14` | ✅ 未触碰 |
| `~/.gemini/config/plugins/taste-muse/` | 56 文件 / 584,599 B；目录 `LastWriteTime = 2026/12/13 23:04:34` | ✅ 未触碰 |
| `~/.codex/AGENTS.md`、`~/.kimi-code/AGENTS.md` | 未在本 M 写入清单内 | ✅ 未触碰 |

### `shipgate doctor`（退出码 0）

```text
ShipGate 0.5.2  ·  node v24.22.1  ·  可分发 skill 32 个
claude  yes 32/32 24 2 v4 -
pi      yes 32/32 24 0(-) v4 on(bypass)
dsh     yes 32/32 0(-) 0(-) v4 on(bypass)
…
产物一致性
✔ 15 个 harness 的产物与 manifest 一致
DOCTOR_EXIT=0
```

- `inject` 列全部为 `v4`（托管区块版本未被破坏）
- 无新增失败项；`Claude-BugHunter 上游有更新` 为施工前既有提示，与本 M 无关

---

## 五、AC 对照

| AC | 判据 | 结果 |
|---|---|---|
| AC-4 | 5 份均有 `.bak-taste-soft-*`、不再含旧强触发句、含 `/taste` 与 `Guardrail 护栏版`、托管区完整、`~/.dsh/AGENTS.md` < 65,536 B | ✅ 全部满足（见第四节表） |
| AC-5 | `~/.gemini/GEMINI.md` 与 `~/.gemini/config/plugins/taste-muse/` 0 变化，`shipgate doctor` 无新增错误 | ✅ 字节/时间戳均与基线一致；`DOCTOR_EXIT=0` |

---

## 六、回滚方式

```powershell
Copy-Item -Force "~/.claude\CLAUDE.md.bak-taste-soft-20261213-234755"      "~/.claude\CLAUDE.md"
Copy-Item -Force "~/AGENTS.md.bak-taste-soft-20261213-234755"              "~/AGENTS.md"
Copy-Item -Force "~/.dsh\AGENTS.md.bak-taste-soft-20261213-234755"        "~/.dsh\AGENTS.md"
Copy-Item -Force "~/.zcode\AGENTS.md.bak-taste-soft-20261213-234755"      "~/.zcode\AGENTS.md"
Copy-Item -Force "~/.pi\agent\APPEND_SYSTEM.md.bak-taste-soft-20261213-234755" "~/.pi\agent\APPEND_SYSTEM.md"
```
