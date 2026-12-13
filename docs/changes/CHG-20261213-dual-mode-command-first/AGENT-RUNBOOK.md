# 执行手册（AGENT-RUNBOOK）

- **变更编号**：`CHG-20261213-dual-mode-command-first`
- **目标执行器**：DeepSeek-Harness（`dsh`）或任意本地 CLI/IDE 执行代理
- **契约入口**：开工前必须先读本文件，再读 [SPEC.md](SPEC.md) 与 [DIAGNOSIS-REPORT.md](DIAGNOSIS-REPORT.md)

---

## 一、6 步机械闭环（每个 Milestone 必走）

```text
1. 读卡定位   → 读 SPEC.md 对应 Milestone 的 8 件套，确认前置依赖与文件白名单
2. 基线取证   → 跑基线/红测命令，确认现状与 SPEC 描述一致（不一致立即停报）
3. 备份改码   → 本机文件先留备份再改；仓库文件按精确锚点改动（绝不越界）
4. 精准验真   → 跑该 M 指定的全部验证命令，记录真实退出码与关键输出
5. 留证登记   → 写入 evidence/M<n>-verification.md，回填 TRACEABILITY.md 与下方 STATE 表
6. 白名单提交 → 仅对仓库内本 M 白名单文件 git add -- <files> → UTF-8 文件提交（严禁 git add . 与 git push）
```

---

## 二、Windows 环境必守命令约定

| 场景 | 正确做法 | 禁止做法 |
|---|---|---|
| 运行 `.sh` 脚本 | `& "C:\Program Files\Git\bin\bash.exe" scripts/check_assets.sh` | 直接 `bash ...`（可能命中 WSL bash 报 `$'\r'` 语法错） |
| 运行 Python 闸门 | 先设 `$env:PYTHONIOENCODING="utf-8"; $env:PYTHONUTF8="1"` 再 `py ...` | 不设 UTF-8 导致中文 stdout 报 `UnicodeEncodeError` |
| 写 5 份规则文件 | 用 `[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))` 保留 `\r\n` | `Set-Content`（PowerShell 5.1 默认 ANSI/BOM） |
| 写中文 Commit | 先把提交说明写入临时 UTF-8 文件再 `git commit -F <tmp>`，随后删除临时文件 | 直接 `git commit -m "中文"`（易被 cp936 弄乱码） |
| 清扫测试目录 | 沙箱测试一律放 `$env:TEMP\...`，测完即删 | 在仓库目录下建测试目录或对真实 `~/.claude/skills` 跑未加 `--target` 的实验脚本 |

---

## 三、进度 STATE 表（每完成一个 M 立刻更新）

| Milestone | 主题 | 依赖 | 状态 | 证据文件 | Commit SHA |
|---|---|---|---|---|---|
| M0 | 修复 `install-claude-skill.sh` 备份缺陷 + 无损升级本机共享 `taste` | — | `done` | `evidence/M0-verification.md` | `64602a6` |
| M1 | 本机 5 份全局规则文件「双大脑」段改为轻量 `/taste` 显式召唤 | M0 | `done` | `evidence/M1-verification.md` | N/A（仓库外） |
| M2 | 仓库新增 `deploy/muse/SKILL.md` + `deploy/install-muse-skill.sh` | M0 | `done` | `evidence/M2-verification.md` | `cb8707e` |
| M3 | 部署手册 + 双语 README + 双语 METHODOLOGY + AGENT-INJECTION + CHANGELOG 同步 | M2 | `done` | `evidence/M3-verification.md` | `1fc41f9` |
| M4 | 六道闸门联合回归 + ShipGate 过闸 + 敏感扫描 + 产出 `RECEIPT.md` | M1, M3 | `done` | `evidence/M4-verification.md` | `da9f755` |

---

## 四、多子代理并行约束（若 `dsh` 拆子代理加速）

- **串行起手**：主代理先独自完成 `M0`。
- **可并行槽位**：`M0` 通过后，可将 `M1`（独占用户主目录 5 份规则文件）与 `M2`（独占仓库 `deploy/muse/SKILL.md` 与 `deploy/install-muse-skill.sh`）并行派发；**严禁两个子代理同时修改 `TRACEABILITY.md` 或 `AGENT-RUNBOOK.md`**（统一由主代理合流回填）。
- **串行收口**：`M2` 验收通过后推进 `M3`；`M1` 与 `M3` 全部通过后由主代理统一完成 `M4` 并产出 `RECEIPT.md`。

---

## 五、交付停机条件（做到这里立刻停手汇报）

满足以下条件即结束本轮执行，**不要 `git push`、不要打 tag、不要把 `tasks/` 移到 `docs/changes/`**：
1. `M0`–`M4` 全部为 `done`；
2. `evidence/M{0,1,2,3,4}-verification.md` 与 `RECEIPT.md` 全部落盘；
3. `git status -sb` 干净，所有本地改动均已按白名单 commit。
