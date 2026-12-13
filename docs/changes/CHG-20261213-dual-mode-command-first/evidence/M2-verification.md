# M2 验收证据：新增跨宿主通用 `Muse` 模板与安装脚本

- **执行日期**：2026-12-13
- **依赖**：M0（`64602a6`）已通过
- **新增文件**：`deploy/muse/SKILL.md`、`deploy/install-muse-skill.sh`

---

## 一、基线取证（新增前）

```text
Test-Path deploy/muse/SKILL.md              → False
Test-Path deploy/install-muse-skill.sh      → False
```

参考基线：`deploy/antigravity/skills/taste-muse/SKILL.md`（75 行，Antigravity 专属版）与 `deploy/install-claude-skill.sh`（52 行）的结构、术语与输出风格，保证同仓风格一致。

---

## 二、新增内容

### 2.1 `deploy/muse/SKILL.md`（UTF-8 LF，无 BOM）

| 契约要求 | 落地位置 |
|---|---|
| Frontmatter `name: taste-muse` + 旗舰模型按需描述 | 第 1–18 行 YAML（含 `NOT intercept routine visual work` 与 4 类条件化场景） |
| 与 `taste`（Guardrail）分工 + 双技能并存（`/taste` vs `/taste-muse`） | §一（4 维对比表 + 并存用法三条） |
| 4 类条件化触发 + 明确不必调用 | §二（4 类 + 4 条不必调用） |
| 轻约束原则（不硬卡 4 色 / 单圆角 / 6 步 / 必写风味日志） | §三（4 条） |
| 四层相对路径索引表（全反引号，无 Markdown 相对链接） | §四（6 行表 + 推荐动线，路径均为 `` `references/...` `` / `` `profiles/taste.json` ``） |
| 在世创作者合规底线 | §五（3 条） |
| 跨宿主通用措辞（不绑 Antigravity 专属工具名） | 全文，明确「可安装进 Claude Code、Codex、OpenClaw 或任意支持 skill 目录约定的 agent」 |

- 全文 **0 个 Markdown 相对链接**（避免 `check_links.py` 判断链），路径一律反引号。
- 0 处本机绝对路径 / 用户名（`check_assets.sh` 通过）。

### 2.2 `deploy/install-muse-skill.sh`（UTF-8 LF，无 BOM，88 行）

| 契约要求 | 落地实现 |
|---|---|
| 默认 `TARGET_ROOT="${HOME}/.claude/skills"`，装到 `$TARGET_ROOT/taste-muse/` | 第 15 行 |
| `--target <skill-root>` 任意指定（含 `--target=` 写法） | 第 18–30 行 |
| `-h` / `--help` | 第 27–30 行（`sed -n '2,11p'`，实测输出完整用法 10 行） |
| 未知参数报错退出码 2 | 第 31–34 行 |
| 校验 `$SRC/deploy/muse/SKILL.md` 与 `$SRC/references/art-seeds.md` | 第 51–53 行（另加 `profiles/` 存在性校验） |
| 重装保护：同时备份 `ART-SEEDS-LOG.md` 与 `art-seeds.md` | 第 57–68 行（与 ADR-03 对齐） |
| 拷贝 `SKILL.md` + `profiles/*.json` + `references/.`，先清三层目录 | 第 70–80 行 |
| 不碰兄弟目录 `$TARGET_ROOT/taste/` | 全程只写 `$DST`（= `$TARGET_ROOT/taste-muse`），无任何 `taste/` 路径 |
| 输出安装结构树 + 「未修改任何全局规则文件；`/taste-muse` 按需召唤，可与 `/taste` 并存」 | 第 82–91 行 |
| 不新建 `.ps1`，自然落入 `deploy/*.sh` MIT 区 | 文件名与路径符合 `LICENSE_ZONES["MIT"]` |
| Windows 路径兜底 | 第 37–41 行：`cygpath -u` 把 `C:\...` 转 `/c/...`（避免反斜杠被 bash 当转义符，令 `--target "$env:TEMP\..."` 可直接使用） |

---

## 三、精确验证（全部实测退出码）

### 3.1 换行与 BOM

```text
deploy/install-muse-skill.sh   BYTES=3967  CR=0  LF=88  BOM=False
```

### 3.2 语法检查

```text
$ & "C:\Program Files\Git\bin\bash.exe" -n deploy/install-muse-skill.sh
BASH_N_EXIT=0
```

### 3.3 `-h` 帮助

```text
$ & "C:\Program Files\Git\bin\bash.exe" deploy/install-muse-skill.sh -h
# install-muse-skill.sh — 把跨宿主通用「Muse 灵感版」美学弹药库（taste-muse）装进任意 agent 的 skill 目录
# 用法：
#   bash deploy/install-muse-skill.sh                            # 默认装到 ~/.claude/skills/taste-muse/
#   bash deploy/install-muse-skill.sh --target ~/.codex/skills    # 装到 <target>/taste-muse/（任意宿主）
#   bash deploy/install-muse-skill.sh -h | --help                 # 查看本用法
#
# 设计要点：
#   1. 只写 <target>/taste-muse/，绝不触碰兄弟目录 <target>/taste/（Guardrail 护栏版可物理并存）。
#   2. 不修改任何全局规则文件（AGENTS.md / CLAUDE.md / GEMINI.md 等）——触发方式由用户按需 /taste-muse。
#   3. 重装前同时备份 references/ART-SEEDS-LOG.md 与 references/art-seeds.md，避免冲掉用户本地实战记录。
HELP_EXIT=0
```

### 3.4 隔离沙箱端到端演练（系统临时目录，测完即删）

```text
$ & "C:\Program Files\Git\bin\bash.exe" deploy/install-muse-skill.sh --target "$env:TEMP/taste-muse-smoke"
✅ taste-muse（跨宿主通用 Muse 灵感版）已安装 → /tmp/taste-muse-smoke/taste-muse
   ├─ SKILL.md                  （条件化触发的艺术灵感弹药库）
   ├─ profiles/taste.json       （seedbrain 检索配置）
   └─ references/
      ├─ SEED-INDEX.md          （374 粒全景索引）
      ├─ art-seeds.md           （L1 总库速查，250+ 种子）
      ├─ moods/                 （L2a 10 份情绪选种档案）
      ├─ code-genes/            （L2b 12 张代码基因卡）
      ├─ chapters/              （L2c 24 章风格原文档）
      └─ ART-SEEDS-LOG.md       （实战踩坑录）
📍 未修改任何全局规则文件；日常通过 /taste-muse 按需召唤，可与强约束版 /taste 并存（互不覆盖）。
SMOKE_INSTALL_EXIT=0
```

产物断言（`$env:TEMP\taste-muse-smoke\taste-muse\`）：

| 断言 | 结果 |
|---|---|
| `SKILL.md` | True |
| `profiles/taste.json` | True |
| `references/art-seeds.md` | True |
| `references/SEED-INDEX.md` | True |
| `references/moods/` | True |
| `references/code-genes/` | True |
| `references/chapters/` | True |
| 兄弟目录 `taste/` **未被创建**（证明不碰 Guardrail 版） | True（`absent`） |

### 3.5 沙箱内检索端到端

```text
$ cd /tmp/taste-muse-smoke/taste-muse && seedbrain match "巴洛克暗黑戏剧海报" --profile profiles/taste.json
EXIT=0

任务：巴洛克暗黑戏剧海报
扫描 374 粒 ｜ 命中 27 ｜ 跨层配额 chapter<=3 code-gene<=2 mood<=2
 1  chapter    8.4  ch-tintoretto    戏剧·4.1 巴洛克·1.1
 2  chapter    8.3  ch-ruisdael      戏剧·4.1 巴洛克·1.1
 3  code-gene  8.3  cg-07-巴洛克聚光  暗黑·4.3 巴洛克·1.1
```

### 3.6 测试产物清扫

```text
Remove-Item -Recurse -Force "$env:TEMP\taste-muse-smoke"
SMOKE_REMOVED=True
```

未在仓库内建任何临时测试目录；未对真实 `~/.claude/skills/` 执行无 `--target` 的演练（真实目录仍只有 M0 升级的 `taste/`，无 `taste-muse/`）。

### 3.7 仓内三闸（含 `git add -N` 两个新文件，使许可分区守卫可见）

```text
$ & "C:\Program Files\Git\bin\bash.exe" scripts/check_assets.sh
资产扫描通过：仓库可安全公开发布。
ASSETS_EXIT=0

$ py scripts/check_integrity.py
 6. 许可覆盖守卫  ✓ 173 个跟踪文件全部落在预期许可分区
 7. LICENSE 与素材同步 ✓（34263 字节 / 779 行）
完整性检查通过。
INTEGRITY_EXIT=0

$ py scripts/check_links.py
✓ 104 个文件的相对链接全部有效
LINKS_EXIT=0
```

> 过程中一次红灯（已修复，如实记录）：首轮 `check_assets.sh` 因 **M0 证据文件**里粘贴了真实安装输出路径（含本机用户主目录）被判「疑似敏感信息」，与 M2 新增文件无关。已把 M0 证据内的真实路径替换为 `$HOME` / `~` 占位，复跑 `ASSETS_EXIT=0`。

---

## 四、AC 对照

| AC | 判据 | 结果 |
|---|---|---|
| AC-6 | 两个文件存在；`bash -n` 退出码 0；`--target <temp>` 沙箱安装 + `seedbrain match` 退出码 0；临时目录已删 | ✅ 全部满足（3.2 / 3.4 / 3.5 / 3.6） |

---

## 五、回滚方式

```bash
git rm --cached deploy/muse/SKILL.md deploy/install-muse-skill.sh
rm -rf deploy/muse deploy/install-muse-skill.sh
```
