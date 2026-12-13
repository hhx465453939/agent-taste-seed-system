#!/usr/bin/env bash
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
set -euo pipefail

TARGET_ROOT="${HOME}/.claude/skills"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      [[ $# -ge 2 ]] || { echo "❌ --target 需要一个参数：<skill-root>" >&2; exit 2; }
      TARGET_ROOT="$2"
      shift 2
      ;;
    --target=*)
      TARGET_ROOT="${1#*=}"
      shift
      ;;
    -h|--help)
      sed -n '2,11p' "$0"
      exit 0
      ;;
    *)
      echo "❌ 未知参数：$1（可选：--target <skill-root> | -h | --help）" >&2
      exit 2
      ;;
  esac
done

# Windows 风格路径兜底：Git Bash / MSYS 下把 C:\... 转成 /c/...，避免反斜杠被当成转义字符
if command -v cygpath >/dev/null 2>&1; then
  case "$TARGET_ROOT" in
    *\\*|*:*) TARGET_ROOT="$(cygpath -u "$TARGET_ROOT")" ;;
  esac
fi

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL="$SRC/deploy/muse"
DST="$TARGET_ROOT/taste-muse"

[[ -f "$TPL/SKILL.md" ]] || { echo "❌ 找不到 $TPL/SKILL.md，请在仓库内运行"; exit 1; }
[[ -f "$SRC/references/art-seeds.md" ]] || { echo "❌ 找不到 $SRC/references/art-seeds.md"; exit 1; }
[[ -d "$SRC/profiles" ]] || { echo "❌ 找不到 $SRC/profiles/（seedbrain 检索配置）"; exit 1; }

mkdir -p "$DST/profiles" "$DST/references"

# 重装保护：旧风味日志与总库都可能含用户自记条目，先双双备份
STAMP="$(date +%Y%m%d-%H%M%S)"
if [[ -f "$DST/references/ART-SEEDS-LOG.md" ]]; then
  BAK_LOG="$DST/references/ART-SEEDS-LOG.md.bak-$STAMP"
  cp "$DST/references/ART-SEEDS-LOG.md" "$BAK_LOG"
  echo "📦 已备份旧风味日志 → $BAK_LOG"
fi
if [[ -f "$DST/references/art-seeds.md" ]]; then
  BAK_L1="$DST/references/art-seeds.md.bak-$STAMP"
  cp "$DST/references/art-seeds.md" "$BAK_L1"
  echo "📦 已备份旧总库副本 → $BAK_L1"
fi

# 1. 跨宿主通用 Muse 模板
cp "$TPL/SKILL.md" "$DST/SKILL.md"

# 2. seedbrain 检索配置
cp "$SRC/profiles/"*.json "$DST/profiles/"

# 3. 四层全量种子库（先清三层目录再覆盖，避免旧条目残留）
rm -rf "$DST/references/chapters" "$DST/references/moods" "$DST/references/code-genes"
cp -R "$SRC/references/." "$DST/references/"

echo "✅ taste-muse（跨宿主通用 Muse 灵感版）已安装 → $DST"
echo "   ├─ SKILL.md                  （条件化触发的艺术灵感弹药库）"
echo "   ├─ profiles/taste.json       （seedbrain 检索配置）"
echo "   └─ references/"
echo "      ├─ SEED-INDEX.md          （374 粒全景索引）"
echo "      ├─ art-seeds.md           （L1 总库速查，250+ 种子）"
echo "      ├─ moods/                 （L2a 10 份情绪选种档案）"
echo "      ├─ code-genes/            （L2b 12 张代码基因卡）"
echo "      ├─ chapters/              （L2c 24 章风格原文档）"
echo "      └─ ART-SEEDS-LOG.md       （实战踩坑录）"
echo "📍 未修改任何全局规则文件；日常通过 /taste-muse 按需召唤，可与强约束版 /taste 并存（互不覆盖）。"
echo "👉 下一步：新会话里用 /taste-muse 显式召唤，或在技能列表里确认 taste-muse 已被识别。"
