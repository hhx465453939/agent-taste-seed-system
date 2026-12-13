# M0 验收证据：修复 `install-claude-skill.sh` 日志备份缺陷并无损升级本机共享 `taste`

- **执行日期**：2026-12-13
- **基线提交**：`8126504`（`main`）
- **执行分支**：`feat/chg-20261213-dual-mode-command-first`
- **M0 commit**：`64602a6`（`fix(deploy): install-claude-skill.sh 重装前同步备份 ART-SEEDS-LOG.md`）
- **执行 shell**：PowerShell 7 + Git Bash 5.2.37（`C:\Program Files\Git\bin\bash.exe`）

---

## 一、基线取证（改动前，复现缺陷）

| 断言 | 命令 | 实测结果 | 结论 |
|---|---|---|---|
| 脚本未备份 `ART-SEEDS-LOG.md` | 直读 `deploy/install-claude-skill.sh` 第 17–22 行 | 仅 `if [[ -f "$DST/references/art-seeds.md" ]]` 单文件备份，全文件无 `ART-SEEDS-LOG` 字样 | ✅ 缺陷成立 |
| 本机缺 profile | `Test-Path "$env:USERPROFILE\.claude\skills\taste\profiles\taste.json"` | `False` | ✅ 旧副本确实缺检索配置 |
| 本机仍调用已废弃脚本 | `Test-Path ...\taste\scripts\seed_brain.py` | `False` | ✅ 旧副本 2026-10-22 版本，检索命令必失败 |
| 本机独有风味日志存在 | 读取 `...\taste\references\ART-SEEDS-LOG.md` | 31 行，末行为 `- 2026-12-13` 开头的一条本地实战记录（249 字符，**项目名与内容按脱敏铁律不落库**） | ✅ 独有条目已定位并另存至系统临时目录 |

> 独有条目全文（**仅存在于本机，严禁入库**）：
> 该条目为**本机私人项目**的实战记录：按仓库脱敏铁律（`AGENTS.md` §5 / CHG 雷区 2），本文档**不复述其项目名与内容**，仅保留「存在且已无损合回」这一事实性结论。合回后的本机文件首行为 `- 2026-12-13 `，末尾仍为一行，未改写其它 35 行。

存储原件：`$env:TEMP\taste-local-entry.txt`（249 字符，UTF-8 无 BOM），仅用于本次合回，未进入仓库任何路径。

---

## 二、仓库脚本改动（`deploy/install-claude-skill.sh`）

重装保护段由「单文件备份」升级为「双文件 + 统一时间戳备份」，与 `deploy/install-antigravity-plugin.sh` 第 41–53 行逻辑对齐：

```bash
# 重装保护：旧种子库与风味日志都可能含用户自记条目，先双双备份（与 install-antigravity-plugin.sh 对齐）
STAMP="$(date +%Y%m%d-%H%M%S)"
if [[ -f "$DST/references/ART-SEEDS-LOG.md" ]]; then
  BAK_LOG="$DST/references/ART-SEEDS-LOG.md.bak-$STAMP"
  cp "$DST/references/ART-SEEDS-LOG.md" "$BAK_LOG"
  echo "📦 已备份旧风味日志 → $BAK_LOG"
fi
if [[ -f "$DST/references/art-seeds.md" ]]; then
  BAK_L1="$DST/references/art-seeds.md.bak-$STAMP"
  cp "$DST/references/art-seeds.md" "$BAK_L1"
  echo "📦 已备份旧种子库（含风味日志）→ $BAK_L1"
fi
```

- 文件体积 2,715 B → 3,042 B；**52 个 CRLF 全保留**，UTF-8 无 BOM（写前/写后均按字节断言）。
- 提交白名单：仅 `deploy/install-claude-skill.sh`（`git diff --cached --name-only` 实测只此一个文件）。

---

## 三、精确验证（全部实测退出码）

### 3.1 语法检查（AC-1）

```text
$ & "C:\Program Files\Git\bin\bash.exe" -n deploy/install-claude-skill.sh
BASH_N_EXIT=0
```

### 3.2 本机共享 taste 升级（真实运行）

```text
$ & "C:\Program Files\Git\bin\bash.exe" deploy/install-claude-skill.sh
📦 已备份旧风味日志 → $HOME/.claude/skills/taste/references/ART-SEEDS-LOG.md.bak-20261213-234427
📦 已备份旧种子库（含风味日志）→ $HOME/.claude/skills/taste/references/art-seeds.md.bak-20261213-234427
✅ taste 美学大脑已安装 → $HOME/.claude/skills/taste
   ├─ SKILL.md                  （审美 OS + 四层查询路由）
   ├─ TASTE.md                  （决策层文档版）
   ├─ profiles/                 （seedbrain 检索配置，相对 skill 根寻址）
   └─ references/
      ├─ art-seeds.md           （L1 总库速查，250+ 种子）
      ├─ moods/                 （L2a 10 份情绪选种档案）
      ├─ code-genes/            （L2b 12 张代码基因卡：CSS 变量+部署提示词）
      └─ chapters/              （L2c 24 章原文风格档）
INSTALL_EXIT=0
```

备份实测落盘（`Get-ChildItem ... -Filter "*.bak-*"`）：

| 备份文件 | 字节 | 时间 |
|---|---|---|
| `ART-SEEDS-LOG.md.bak-20261213-234427` | 3,297 | 2026-12-13 23:44:27 |
| `art-seeds.md.bak-20261213-234427` | 91,481 | 2026-12-13 23:44:27 |

### 3.3 本机独有条目无损合回（AC-3）

| 断言 | 实测 |
|---|---|
| 覆盖后新日志不含该条目（证明确被覆盖过） | `CONTAINS_20261213=False` |
| 备份中存在原文 | `.bak-20261213-234427` 3,297 B，末行即该条目 |
| 合回后行数 | 35 → **36 行** |
| 合回后字节 / 换行 / BOM | 4,070 → **4,512 B**；36 CRLF；**无 BOM** |
| 末行匹配 `- 2026-12-13` | `LAST_LINE_MATCH=True` |
| 合回附加方式 | 原样整行追加，未改写其它 35 行任一字节（`$t + $entry + "`r`n"`，非重建） |

### 3.4 检索链路端到端（AC-2）

```text
$ cd ~/.claude/skills/taste && seedbrain match "科技感深色看板" --profile profiles/taste.json
EXIT=0

任务：科技感深色看板
扫描 374 粒 ｜ 命中 2 ｜ 跨层配额 chapter<=3 code-gene<=2 mood<=2
 1  mood          3.3  1.00  md-01-科技酷感     科技·4.8
 2  code-gene     2.5  0.72  cg-02-赛博霓虹     科技·4.8
```

- `~/.claude/skills/taste/profiles/taste.json` → **存在**（升级前 `False`）
- `~/.zcode/skills/taste` → **Junction → `~/.claude\skills\taste`**，`profiles/taste.json` 可读（联接自动同步）

### 3.5 免动端零影响

| 断言 | 实测 |
|---|---|
| `~/.gemini/config/plugins/taste-muse/skills/taste-muse/SKILL.md` | 6,033 B，`LastWriteTime=2026/12/13 23:04:34`（**早于本次安装 23:44:27，未被触碰**） |
| `~/.gemini/config/plugins/taste-muse/` 目录 | `LastWriteTime=2026/12/13 23:04:34`，未变 |

### 3.6 仓内快检

```text
$ py scripts/check_integrity.py
（1 种子库条目数 / 2 体积下限 / 3 分章免责头 / 4 许可与合规文件 / 5 演示页与截图配对 /
 6 许可覆盖守卫 171 个跟踪文件 / 7 LICENSE 与素材同步 —— 全项 ✓）
完整性检查通过。
INTEGRITY_EXIT=0

$ git diff 8126504 -- references/    （输出为空 → 仓库风味日志未被混入私人条目）
```

---

## 四、AC 对照

| AC | 判据 | 结果 |
|---|---|---|
| AC-1 | 脚本命中 `ART-SEEDS-LOG` 备份逻辑 + `bash -n` 退出码 0 | ✅ 命中（第 19–23 行）；`BASH_N_EXIT=0` |
| AC-2 | 两端 `profiles/taste.json` 存在 + `seedbrain match` 退出码 0（374 粒） | ✅ 两端均存在；`EXIT=0`，`扫描 374 粒` |
| AC-3 | 本机保留 `- 2026-12-13` 且留 `.bak-*`；仓库未被混入（`git diff 8126504 -- references/` 为空） | ✅ 36 行含该条目；两份 `.bak-20261213-234427`；仓库 diff 为空 |

---

## 五、回滚方式

```bash
git checkout 8126504 -- deploy/install-claude-skill.sh
cp ~/.claude/skills/taste/references/ART-SEEDS-LOG.md.bak-20261213-234427 \
   ~/.claude/skills/taste/references/ART-SEEDS-LOG.md
```
