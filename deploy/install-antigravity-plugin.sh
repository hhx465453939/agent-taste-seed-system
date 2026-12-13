#!/usr/bin/env bash
# install-antigravity-plugin.sh — 把轻约束版美学弹药库（taste-muse）装进本机 Antigravity 本地插件目录
# 目标：~/.gemini/config/plugins/taste-muse/
#
# 为什么走 Antigravity 原生 Plugin 而不是 ~/.gemini/config/skills/taste/：
#   1. 许多多 agent 宿主把 ~/.gemini/config/skills/ 联接到 ~/.claude/skills/；
#      走独立插件目录可与 Claude Code 等其他 agent 的强约束版 taste 100% 物理隔离。
#   2. 不改动 ~/.gemini/GEMINI.md（避免撞上 24KB 单文件上限或被全局渲染工具覆写）。
#   3. 在 Antigravity 插件管理页可随时一键启停，免重启生效。
#
# 用法：
#   bash deploy/install-antigravity-plugin.sh              # 默认：插件 Skill + 3 行解绑说明（推荐）
#   bash deploy/install-antigravity-plugin.sh --no-rules   # 仅插件 Skill，不装 rules/AGENTS.md
set -euo pipefail

WITH_RULES=1
for arg in "$@"; do
  case "$arg" in
    --no-rules) WITH_RULES=0 ;;
    -h|--help)
      sed -n '2,15p' "$0"
      exit 0
      ;;
    *)
      echo "❌ 未知参数：$arg（可选：--no-rules）" >&2
      exit 2
      ;;
  esac
done

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL="$SRC/deploy/antigravity"
PLUGIN_DST="${HOME}/.gemini/config/plugins/taste-muse"
SKILL_DST="$PLUGIN_DST/skills/taste-muse"

[[ -f "$TPL/plugin.json" ]] || { echo "❌ 找不到 $TPL/plugin.json，请在仓库内运行"; exit 1; }
[[ -f "$TPL/skills/taste-muse/SKILL.md" ]] || { echo "❌ 找不到 $TPL/skills/taste-muse/SKILL.md"; exit 1; }
[[ -f "$SRC/references/art-seeds.md" ]] || { echo "❌ 找不到 $SRC/references/art-seeds.md"; exit 1; }

mkdir -p "$SKILL_DST/profiles" "$SKILL_DST/references"

# 重装保护：先备份已有风味日志与总库（如有用户自记条目）
STAMP="$(date +%Y%m%d-%H%M%S)"
if [[ -f "$SKILL_DST/references/ART-SEEDS-LOG.md" ]]; then
  BAK_LOG="$SKILL_DST/references/ART-SEEDS-LOG.md.bak-$STAMP"
  cp "$SKILL_DST/references/ART-SEEDS-LOG.md" "$BAK_LOG"
  echo "📦 已备份旧风味日志 → $BAK_LOG"
fi
if [[ -f "$SKILL_DST/references/art-seeds.md" ]]; then
  BAK_L1="$SKILL_DST/references/art-seeds.md.bak-$STAMP"
  cp "$SKILL_DST/references/art-seeds.md" "$BAK_L1"
  echo "📦 已备份旧总库副本 → $BAK_L1"
fi

# 1. 插件清单
cp "$TPL/plugin.json" "$PLUGIN_DST/plugin.json"

# 2. 极简解绑规则（默认安装；--no-rules 时移除）
if [[ "$WITH_RULES" -eq 1 ]]; then
  mkdir -p "$PLUGIN_DST/rules"
  cp "$TPL/rules/AGENTS.md" "$PLUGIN_DST/rules/AGENTS.md"
else
  rm -rf "$PLUGIN_DST/rules"
fi

# 3. 轻约束版 Skill + seedbrain 检索配置 + 四层全量种子库
cp "$TPL/skills/taste-muse/SKILL.md" "$SKILL_DST/SKILL.md"
cp "$SRC/profiles/"*.json "$SKILL_DST/profiles/"
rm -rf "$SKILL_DST/references/chapters" "$SKILL_DST/references/moods" "$SKILL_DST/references/code-genes"
cp -R "$SRC/references/." "$SKILL_DST/references/"

echo "✅ taste-muse（Antigravity 轻约束版）已安装 → $PLUGIN_DST"
echo "   ├─ plugin.json                         （Antigravity 本地插件清单）"
if [[ "$WITH_RULES" -eq 1 ]]; then
  echo "   ├─ rules/AGENTS.md                     （3 行解绑说明：原生创意优先，按需参考）"
else
  echo "   ├─ rules/                              （已跳过：--no-rules 纯 Skill 模式）"
fi
echo "   └─ skills/taste-muse/"
echo "      ├─ SKILL.md                         （条件化触发的艺术灵感弹药库）"
echo "      ├─ profiles/taste.json              （seedbrain 检索配置）"
echo "      └─ references/                      （四层全库 + 374 粒全景索引 + 风味日志）"
echo "📍 物理隔离：未修改 ~/.gemini/GEMINI.md，也未动 ~/.gemini/config/skills/（不影响 Claude Code 等其他 agent）。"
echo "👉 管理开关：在 Antigravity 中打开 customization://taste-muse 即可随时一键启停（免重启生效）。"
