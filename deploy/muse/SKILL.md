---
name: taste-muse
description: >-
  On-demand art-style seed library and visual inspiration palette (Muse mode)
  for high-capability flagship models such as Claude, GPT and Gemini. It does
  NOT intercept routine visual work: skip it for ordinary UI tweaks, or when the
  model's native visual creativity already yields a strong, distinctive result.
  Activate conditionally when: (1) the user explicitly invokes /taste-muse, names
  an art movement, or asks to consult the aesthetic / taste seed library;
  (2) you must produce several stylistically distinct options or a series and
  want to avoid aesthetic repetition; (3) an initial draft feels
  generic or templated and needs a sharp stylistic anchor to break out; or
  (4) exact historical artist prompt keywords (for image generation) or proven
  CSS gene / contrast references (for web, poster, UI) would sharpen the output.
---

# 🎨 Taste Muse — 按需艺术灵感弹药库（跨宿主通用 · Muse 模式）

> **定位**：这是给**高能力旗舰模型**（Claude / GPT / Gemini 等）准备的**按需风格词典与灵感发散器**，与面向中小模型、强流程保下限的 `taste`（**Guardrail 护栏版**）分工互补。
>
> **核心原则**：**模型原生创造力永远第一，种子库是拓上限的弹药，不是锁下限的紧箍咒。**
>
> **跨宿主通用**：本技能不绑定任何特定宿主或专属工具名，可安装进 Claude Code、Codex、OpenClaw 或任意支持 skill 目录约定的 agent（安装脚本见仓库 `deploy/install-muse-skill.sh`，支持 `--target <skill-root>`）。

---

## 一、与 `taste`（Guardrail 护栏版）的分工与并存用法

| 维度 | `taste`（Guardrail 护栏版） | `taste-muse`（Muse 灵感版 · 本技能） |
|---|---|---|
| 服务对象 | DeepSeek / GLM / 开源 harness 等中小模型 | Claude / GPT / Gemini 等旗舰强审美模型 |
| 触发方式 | 强流程护栏，可对视觉任务硬拦截 | **不强制拦截**，条件化按需召唤 |
| 执行强度 | 6 步固定流程 + 情绪定位 + 风味日志 | 轻约束：拆解取用、自由融合 |
| 目标 | **保下限**（不让默认 AI 味审美漏过去） | **拓上限**（在已经不错的基础上做出辨识度） |

**双技能并存用法**

- 两个技能**可同时安装、物理并存、互不覆盖**（安装脚本只写 `taste-muse/` 子目录，不碰兄弟目录 `taste/`）。
- 显式召唤优先：**`/taste` 走护栏，`/taste-muse` 走灵感**。用户点名哪个就调哪个；没有点名时按本节第四部分的「不必调用」默认放手原生创作。
- 同一个任务不必两套都跑：要**保底可控**选 `taste`；要**发散/破局/精准关键词**选 `taste-muse`；两者结论冲突时以用户显式指定的那个为准。

---

## 二、什么时候值得翻库（4 类条件化触发场景）

满足以下任一条件时再调用；常规视觉创作直接发挥原生审美即可：

1. **用户显式召唤 / 点名**：用户输入 `/taste-muse`，或指定了特定艺术流派、画家气质、东西方复古/先锋氛围，或明确要求参考美学种子库。
2. **多方案发散 / 防撞车**：需要一口气做 3–5 套气质迥异的视觉方案或系列海报，借用全库 374 粒种子打破直觉惯性。
3. **初稿破局**：初稿显得偏常规、出现「居中标题 + 三张等距卡片 + 蓝紫渐变」等模板味，或用户反馈「不够惊艳 / 缺记忆点」时，从库里抓 1–2 个高辨识度基因破局。
4. **精准跨媒介落点**：
   - **生图**：提取 `references/chapters/` 或 `references/art-seeds.md` 中整理好的英文 `AI:` Prompt Keywords 与技法锚点（比泛形容词更精确）；
   - **前端 / 数据可视化**：参考 `references/code-genes/` 的色彩系统、排版张力与对比度踩坑经验，同时**完全保留现代交互、动效、响应式布局与原创结构**；
   - **PPT / 文档排版 / 穿搭家居等审美咨询**：借五基因视角（色彩 × 光线 × 笔触 × 构图 × 情绪）快速组织出有艺术史依据、层次分明的建议。

### 明确不必调用的场景

- 常规功能性 UI 修改、已有完整设计规范 / 品牌视觉体系的项目；
- 用户已给出明确参考图、配色或设计稿；
- 初稿已经扎实可信，只是做局部文案或间距微调；
- 你自身的原生构图与审美直觉已经足够惊艳且贴合场景。

---

## 三、怎么用才不束缚创造力（轻约束原则）

- **拆解取用，不照抄模板**：可以从一粒种子里只借「光线逻辑」（如卡拉瓦乔单一暖光源），或只借「构图气口」（如马远一角留白），其余部分自由发挥。
- **不设机械硬上限**：**不硬卡**「颜色 ≤4」「全图只能一种圆角」「必须先报情绪关键词才能动笔」「必须走完 6 步」。一切以最终画面张力、可读性与用户体验为准。
- **自由融合现代语汇**：古典 / 艺术史基因可以大胆与现代排版、微交互、玻璃态、动态数据可视化结合，只要主视觉气质不打架即可。
- **风味日志按需记档**：**不强制**每次交付都写日志；仅当沉淀出特别好用或踩了大坑的组合、或用户要求记录时，顺手记入 `references/ART-SEEDS-LOG.md`（可选运行 `seedbrain pick <id> --profile profiles/taste.json` 避免短期重复）。

---

## 四、弹药库四层索引（全部在本 skill 内部，按需读取）

> 严禁把 `references/art-seeds.md` 或 `references/chapters/` 全文塞进上下文——只按需查命中的局部文件。

| 层 | 相对路径（相对本 skill 根） | 适用时机 | 内容 |
|---|---|---|---|
| **全景检索** | `references/SEED-INDEX.md` + `profiles/taste.json` | 想跨全库发散或找冷门风格 | 全库 374 粒等距平铺；若本机已装 `seedbrain`，在本 skill 根目录跑 `seedbrain match "<画面需求>" --profile profiles/taste.json` 拿 IDF 加权候选 |
| **情绪选种档** | `references/moods/`（10 份） | 已有明确情绪氛围，想看几条成熟路线对比 | 科技酷感 / 梦幻治愈 / 热血冲击 / 庄重典雅 / 甜美容爱 / 孤独诗意 / 荒诞幽默 / 暗黑崇高 / 清晰理性 / 东方古韵 |
| **代码基因卡** | `references/code-genes/`（12 张） | 写网页 / 长图 / 看板想直接参考配色与反模式 | 现成 CSS 变量块 + 排版思路 + 常见翻车点（可自由改写，不必照抄） |
| **风格章档** | `references/chapters/`（24 章 + 后记） | 需要具体艺术家技法细述或英文生图关键词 | 分章风格原文与 `AI:` Prompt Keywords |
| **单行总表** | `references/art-seeds.md` | 按关键词快速检索某位艺术家 / 流派 | 250+ 艺术家单行速查表 |
| **实战踩坑录** | `references/ART-SEEDS-LOG.md` | 避开已验证的暗底对比度 / 字体等坑，或沉淀新配方 | 历史搭配效果与踩坑记录（如暗底次级字亮度要求） |

### 推荐速查动线

- **找灵感 / 多方案发散**：先在 skill 根目录跑一次 `seedbrain match "<需求>" --profile profiles/taste.json`（或扫一眼 `references/SEED-INDEX.md`）→ 挑 1–2 个有意思的锚点 → 只读对应章节 / 基因卡的局部细节 → 放手原创。
- **诊断画面为什么平庸**：用五基因快速扫一遍——色彩 × 光线 × 笔触 × 构图 × 情绪——通常只调其中 1–2 个最平淡的基因位就能质变。

---

## 五、合规底线（与 `taste` 一致，不可协商）

- 涉及**在世创作者**时，只吸收可公开讨论的视觉特征与技法语言，**不把「复刻 XX 画师个人风格」作为交付卖点或宣传话术**；
- 不把历史艺术家姓名当作「指定画师出图」的指令搬运，只作为风格谱系的检索锚点；
- 引用种子库内容时保留 `TASTE.md` 的署名与许可口径（内容 CC BY 4.0）。
