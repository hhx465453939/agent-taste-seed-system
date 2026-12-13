# Antigravity 部署 — Taste Muse（按需轻约束版）

> **方案定位：本地插件（`~/.gemini/config/plugins/taste-muse/`）+ 条件化触发 Skill + 零全局规则侵入（不碰 `~/.gemini/GEMINI.md`）。**
>
> 与面向通用 / 弱模型的强约束版 `taste`（每次视觉必走 6 步护栏）不同，本适配版专为原生审美与创意能力较强的 **Antigravity / Gemini** 设计：把系统从「强制护栏」翻转为「**按需查阅的艺术灵感弹药库**」，最大化保留模型原生创造力。

---

## 与通用 `deploy/muse/` 的分工（先确认你没装错）

| 场景 | 走哪条 | 为什么 |
|---|---|---|
| Antigravity / Gemini 原生宿主 | [`deploy/install-antigravity-plugin.sh`](install-antigravity-plugin.sh) | Antigravity 原生插件能隔离共享联接（很多环境把 `~/.gemini/config/skills` 联接到 `~/.claude/skills`），装进独立插件目录才不会和 Claude Code 的 `taste` 互相干扰 |
| Claude Code / Codex / OpenClaw / 通用 agent（旗舰模型） | [`deploy/install-muse-skill.sh`](install-muse-skill.sh) `--target <skill-root>` | 跨宿主通用模板，装进该 agent 自己的 skill 目录即可，不依赖 Antigravity 的插件结构 |

两者共用同一套 `references/` 四层种子库与 `profiles/taste.json`，差别只在**宿主落点与解绑规则**：Antigravity 版带 `plugin.json` + 3 行 `rules/AGENTS.md`；通用版只装 skill 本体，不碰任何全局规则文件。

---

## 为什么 Antigravity 要用独立插件版（而不是复用 `taste`）

1. **降低约束、解放上限**：默认直接走模型原生审美与现代交互直觉；不再强制「先报情绪再动笔」「颜色 ≤4」「单圆角」「必写风味日志」，只在以下 4 类场景按需翻库：
   - 用户明确点名特定艺术流派 / 画家气质 / 要求查美学库；
   - 需要一次产出多套差异化视觉方案（防撞车，用 `seedbrain match` 从全库 374 粒里发散）；
   - 初稿显得偏常规 / 有模板味，需要抓 1–2 个风格锚点破局；
   - 生图需要精准英文技法关键词（Prompt Keywords），或写网页/海报想快速参考现成 CSS 变量与暗底对比度踩坑记录。
2. **与 Claude Code 等多 agent 100% 物理隔离**：很多多 agent 环境会把 `~/.gemini/config/skills/` 联接到 `~/.claude/skills/`。装进 Antigravity 独有的 `~/.gemini/config/plugins/taste-muse/`，完全不影响 Claude Code / Codex / pi 等其他 agent 继续使用强约束版 `taste`。
3. **零侵入 `GEMINI.md`**：不往 `~/.gemini/GEMINI.md` 追加任何内容（避免触碰 24,000 字节单文件截断上限或被环境初始化工具覆写）。默认附带一份仅 3 行的插件内解绑说明（`rules/AGENTS.md`），彻底屏蔽共享目录里强制版 `taste` 的误约束；在 Antigravity 里关闭插件时，Skill 与这 3 行说明会一起干净下线。

---

## 方式 A：一键脚本（推荐，macOS / Linux / Windows Git Bash）

在本仓库根目录（或任意目录）执行：

```bash
git clone https://github.com/hhx465453939/agent-taste-seed-system.git ~/agent-taste-seed-system
# 默认安装：插件 Skill + 3 行解绑说明（推荐）
bash ~/agent-taste-seed-system/deploy/install-antigravity-plugin.sh

# 若你不需要 3 行解绑说明（只要纯 Skill），追加 --no-rules：
# bash ~/agent-taste-seed-system/deploy/install-antigravity-plugin.sh --no-rules
```

装完后的目录结构（四层全库都在插件的 skill 内部，免疫 workspace 自动清理）：

```text
~/.gemini/config/plugins/taste-muse/
├── plugin.json                         Antigravity 本地插件清单
├── rules/
│   └── AGENTS.md                       3 行解绑说明（--no-rules 时不生成）
└── skills/
    └── taste-muse/
        ├── SKILL.md                    条件化触发的轻约束版 Skill
        ├── profiles/
        │   └── taste.json              seedbrain 检索配置（相对 skill 根寻址）
        └── references/
            ├── SEED-INDEX.md           374 粒全库等距索引
            ├── seed-index.jsonl        seedbrain 机器检索索引
            ├── art-seeds.md            L1 总库速查（250+ 艺术家）
            ├── ART-SEEDS-LOG.md        风味日志与踩坑记录（按需参考/回填）
            ├── moods/                  L2a 情绪选种档 ×10
            ├── code-genes/             L2b 代码基因卡 ×12
            └── chapters/               L2c 风格章档 ×24 + 后记
```

---

## 方式 B：手动安装（Windows PowerShell / 无 Bash 环境）

在本仓库根目录执行：

```powershell
$PluginDst = Join-Path $env:USERPROFILE ".gemini\config\plugins\taste-muse"
$SkillDst  = Join-Path $PluginDst "skills\taste-muse"

New-Item -ItemType Directory -Force -Path (Join-Path $PluginDst "rules"), (Join-Path $SkillDst "profiles"), (Join-Path $SkillDst "references") | Out-Null

Copy-Item "deploy\antigravity\plugin.json"                (Join-Path $PluginDst "plugin.json") -Force
Copy-Item "deploy\antigravity\rules\AGENTS.md"            (Join-Path $PluginDst "rules\AGENTS.md") -Force
Copy-Item "deploy\antigravity\skills\taste-muse\SKILL.md" (Join-Path $SkillDst "SKILL.md") -Force
Copy-Item "profiles\*.json"                               (Join-Path $SkillDst "profiles\") -Force
Copy-Item "references\*"                                  (Join-Path $SkillDst "references\") -Recurse -Force
```

> 若想装纯 Skill（不要 3 行解绑说明），跳过复制 `rules\AGENTS.md` 那一行即可。

---

## 验证

### 1. 文件与检索链路自检

```bash
SKILL_ROOT="$HOME/.gemini/config/plugins/taste-muse/skills/taste-muse"
test -r "$HOME/.gemini/config/plugins/taste-muse/plugin.json" && echo "PLUGIN OK"
test -r "$SKILL_ROOT/SKILL.md"                                && echo "SKILL OK"
test -r "$SKILL_ROOT/references/art-seeds.md"                 && echo "L1 OK"
test -d "$SKILL_ROOT/references/moods"                        && echo "L2a OK"
test -d "$SKILL_ROOT/references/code-genes"                   && echo "L2b OK"
test -d "$SKILL_ROOT/references/chapters"                     && echo "L2c OK"
test -r "$SKILL_ROOT/profiles/taste.json"                     && echo "PROFILE OK"

# 端到端（需已装 seedbrain 引擎）：profile 能解析全库 374 粒种子
(cd "$SKILL_ROOT" && seedbrain match "宋画留白与现代极简网页" --profile profiles/taste.json >/dev/null && echo "MATCH OK")
```

### 2. 行为验收（新开一轮对话）

- **不被强约束**：让 Antigravity 做一个常规现代产品落地页或微调 UI —— 它应直接发挥原生创意，**不会**机械背诵 6 步流程或强行套复古模板；
- **按需能召回**：对它说「用美学弹药库给我发散 3 套风格迥异的海报方案」或「检索卡拉瓦乔戏剧光感关键词写一段生图提示词」—— 它应能自然调用 `taste-muse`，从 `references/` 或 `seedbrain match` 里精准取出灵感锚点并融入创作。

---

## 启停与卸载

- **一键开关**：在 Antigravity 中打开 `customization://taste-muse`（Customizations 页面），可直接启用、停用或卸载，实时生效、无需重启；
- **与模板同步**：所有模板源文件均位于本仓库 [`deploy/antigravity/`](antigravity/)，仓库更新后重新运行 `install-antigravity-plugin.sh` 即可无损升级（重装前会自动备份风味日志）。
