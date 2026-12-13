# Claude Code 部署 — 美学大脑

> 方案：**薄全局注入（CLAUDE.md）+ 美学 skill 调用 + 厚实种子库 reference（四层：总库/情绪档/代码基因卡/风格章档）**。
> 日常会话只背 ~10 行薄注入；约 300KB 种子库躺在 skill 目录里按需查，不占上下文。

## 模式选型：`taste`（Guardrail 护栏版）vs `taste-muse`（Muse 灵感版）

| 维度 | `taste`（Guardrail 护栏版） | `taste-muse`（Muse 灵感版） |
|---|---|---|
| 服务对象 | DeepSeek / GLM / 开源 harness 等中小模型 | 原生 Claude / GPT / Gemini 等旗舰强审美模型 |
| 触发方式 | 强流程护栏（可对视觉任务硬拦截） | **不强制拦截**，条件化按需召唤 |
| 执行强度 | 6 步固定流程 + 情绪定位 + 风味日志 | 轻约束：拆解取用、自由融合现代交互 |
| 目标 | **保下限**：不让「AI 味默认审美」漏过去 | **拓上限**：在已经不错的基础上做出辨识度 |
| 召唤方式 | `/taste` | `/taste-muse` |

- **两个技能可同时安装、物理并存、互不覆盖**（`install-muse-skill.sh` 只写 `taste-muse/`，不动兄弟目录 `taste/`）。
- 没有显式召唤时，日常 UI 微调与已有设计规范的项目直接走原生审美，不走流程。
- 同一个任务不必两套都跑；两者结论冲突时以用户显式指定的那个为准。

## 为什么装在 skill 内部（而不是 workspace / 主目录某个文件夹）

**因为很多 agent 宿主在宿主机配置了 workspace 自动清理**——定期把 workspace 内的文件转移到 archive 类路径，或直接删除。种子库一旦落在被清理策略覆盖的目录里，被搬走后注入提示词里写死的路径就**永久失效，而且没有任何报错**：agent 每次都"查库"，每次都查不到，静默退化成 AI 味默认审美。

`~/.claude/skills/taste/references/` 位于 skill 内部——`skills/` 的语义是「这个 agent 的能力集合」，清理策略针对的是人格/工作区，不会动能力目录。**按语义分层，而不是按目录是否写保护分层。**

## 方式 A：一键脚本（推荐）

```bash
git clone https://github.com/hhx465453939/agent-taste-seed-system.git
bash agent-taste-seed-system/deploy/install-claude-skill.sh
```

脚本做的事：建 `~/.claude/skills/taste/` → 拷入 `SKILL.md`（来自仓库根 `SKILL.md`）、`TASTE.md`、`profiles/`（seedbrain 检索配置）→ `references/` 整目录覆盖拷贝（art-seeds 总库 + moods/ + code-genes/ + chapters/ 四层全量，重装前预清理三个子目录）。已装过会先**同时备份** `references/ART-SEEDS-LOG.md` 与 `references/art-seeds.md`（各生成 `.bak-<时间戳>` 副本）再覆盖——**风味日志不会再被静默冲掉**。

**旗舰模型想再装一套「Muse 灵感版」（与 `taste` 并存、互不覆盖）**：

```bash
bash agent-taste-seed-system/deploy/install-muse-skill.sh
# → ~/.claude/skills/taste-muse/（默认落点）
# 换宿主或换落点用 --target，例如：--target "$HOME/.codex/skills"
```

它默认落点 `~/.claude/skills/taste-muse/`，重装前同样双备份 `ART-SEEDS-LOG.md` 与 `art-seeds.md`，且**只写 `taste-muse/`、不碰 `taste/`、不改任何全局规则文件**。

## 方式 B：手动（在本仓库根目录执行）

```bash
SKILL_ROOT="$HOME/.claude/skills/taste"
mkdir -p "$SKILL_ROOT/references" "$SKILL_ROOT/profiles"
cp SKILL.md "$SKILL_ROOT/SKILL.md"
cp TASTE.md "$SKILL_ROOT/TASTE.md"
cp profiles/*.json "$SKILL_ROOT/profiles/"      # 漏了它 seedbrain 找不到 profile，选种必失败
cp -R references/. "$SKILL_ROOT/references/"   # 整目录覆盖拷贝，四层全量
```

## 第二步：薄注入片段（必做，二选一，复制整段贴进 `~/.claude/CLAUDE.md` 末尾）

### 推荐：轻量 `/taste` 显式召唤版（抗长上下文遗忘、不打扰日常 UI 改动）

```markdown
## 🎨 美学大脑（Taste Seed System · 轻量按需版）

本机已装备美学大脑（Guardrail 护栏版）：24 章 250+ 艺术家 + 10 情绪档 + 12 代码基因卡 + 374 粒全景索引（`~/.claude/skills/taste/`）。

- **默认不拦截**：常规 UI 微调、已有设计规范或参考图的项目，直接按原生审美做，不走流程。
- **显式召唤优先**：用户输入 `/taste`、点名美学大脑 / 艺术流派，或做需要高辨识度美学的海报 / 长图 / PPT / 落地页 / 生图提示词时，先调用 `taste` skill 再动手（长上下文里以用户 `/taste` 显式召唤为准，避免遗忘与误伤常规改动）；想走灵感发散用 `/taste-muse`。
- **流程（被召唤时）**：情绪定位（读者该感受什么，一个词）→ 四层路由选 1 主 + 1 辅基因 → 按媒介翻译成具体参数（HTML→CSS 变量 / PPT→版式 / Word→字体行距样式 / 生图→Prompt Keywords）→ 一句话自检 → 交付后记风味日志。
- **种子库落点**：全部在 skill 内部（`~/.claude/skills/taste/references/`），引用一律相对 skill 根。**禁止把种子库放进任何 workspace 目录**（会被自动清理搬走）。
- **红线不变**：禁止「AI 味默认审美」（通用卡片 / 蓝紫渐变）；一组作品一个主基因；种子库按需查询、禁止全文注入上下文。
```

### 可选：强触发护栏版（始终拦截；中小模型或「交付下限优先」时用）

```markdown
## 🎨 美学大脑（Taste Seed System）

本机 Claude Code 已装备美学大脑：24 章 250+ 艺术家风格种子库 + 情绪档 + 代码基因卡（`~/.claude/skills/taste/`）。

- **触发**：任何涉及审美与视觉呈现的任务（长图/海报/PPT/图表/插画/UI/皮肤/封面/配图/配色/前端页面视觉/视频分镜/文生图提示词/Word 与文档排版/生活与社会关系审美咨询）——先调用 `taste` skill 再动手。
- **流程**：情绪定位（读者该感受什么，一个词）→ 按四层路由查种子（moods/ 情绪档 → code-genes/ 抄 CSS 参数 → chapters/ 深挖艺术家）选 1 主 + 1 辅基因 → 按媒介翻译成具体参数（HTML→CSS 变量 / PPT→版式 / Word→字体行距样式 / 生图→Prompt Keywords / 生活→材质色彩）→ 一句话自检 → 交付后记风味日志。
- **种子库落点**：全部在 skill 内部（`~/.claude/skills/taste/references/`），引用一律相对 skill 根（`references/art-seeds.md` 等）。**禁止把种子库放进任何 workspace 目录**——会被 workspace 自动清理搬走，导致引用永久失效。
- **激活词原理**：艺术家名/风格名是 LLM 预训练美学基因的激活锚点，prompt 直接点名（如「马远一角构图」）比形容词精准。
- **红线**：禁止"AI 味默认审美"（通用卡片/蓝紫渐变）；一组作品一个主基因，敢混搭只混一层；种子库按需查询、禁止全文注入上下文。
```

> 已有全局规则的项目（CLAUDE.md 内容很多）也只加这 ~10 行——种子库永远不进 CLAUDE.md。

## 第三步：验证

```bash
SKILL_ROOT="$HOME/.claude/skills/taste"
test -r "$SKILL_ROOT/references/art-seeds.md" && echo "L1 OK"
test -d "$SKILL_ROOT/references/moods"        && echo "L2a OK"
test -d "$SKILL_ROOT/references/code-genes"   && echo "L2b OK"
test -d "$SKILL_ROOT/references/chapters"     && echo "L2c OK"
test -r "$SKILL_ROOT/profiles/taste.json"     && echo "PROFILE OK"

# 端到端（需已装 seedbrain 引擎）：profile 能解析种子库
(cd "$SKILL_ROOT" && seedbrain match "赛博霓虹风格的长图" --profile profiles/taste.json >/dev/null && echo "MATCH OK")
```

新开一个 Claude Code 会话，说「给我做一张 XX 主题的海报」。合格表现：

1. 它先问/先定**情绪关键词**，再动手
2. 交付时能一句话说出「这张作品的风格基因是什么（主+辅）」
3. `~/.claude/skills/taste/references/art-seeds.md` 末尾出现新的风味日志条目

## 风味日志的回流

日志记在安装副本（`~/.claude/skills/taste/references/art-seeds.md` 末尾，另有独立的风味日志文件 `~/.claude/skills/taste/references/ART-SEEDS-LOG.md`）。本仓库是上游：验证过的好搭配，定期把日志新条目同步回本仓库 `references/art-seeds.md`（重装脚本覆盖前会**同时备份** `art-seeds.md` 与 `ART-SEEDS-LOG.md`）。重装后想找回旧日志看 `references/art-seeds.md.bak-*` 或 `references/ART-SEEDS-LOG.md.bak-*`。
