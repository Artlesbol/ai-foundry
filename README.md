# ai-foundry

个人 AI 工程工具箱，收录可复用的 Agent Skills、软件配置、操作指南（SOP）和自动化脚本。目标是在 Apple Silicon MacBook 和 Linux 服务器上使用同一套经过验证的工作流。

## 配置 Zsh

在仓库根目录，以需要使用 Zsh 的账号运行以下命令。

```bash
./scripts/bootstrap/setup-zsh.sh
```

脚本安装 Zsh、Oh My Zsh、语法高亮、Tab 补全和历史命令建议，备份需要修改的已有配置，并将当前用户的默认登录 Shell 切换为 Zsh。重新登录后生效。只想先体验时加上 `--no-chsh`，然后运行 `zsh`。

详见 [Zsh 安装、验证与回退](tools/zsh/)。其他工具仍按清单规划，暂未实现整机自动安装或跨机同步。

## 选择机器清单

先看共用清单，再叠加一份机器清单。两端共用的 Skills 只登记一次。

| 清单 | 适用环境 | 规划内容 |
| --- | --- | --- |
| [common.toml](profiles/common.toml) | 两端共用 | [Git](tools/git/)、[Zsh](tools/zsh/)、[GitHub CLI](tools/github-cli/)、[Codex CLI](tools/codex/)、共用 Skills |
| [macbook.toml](profiles/macbook.toml) | macOS · Apple Silicon | [Paseo Desktop](tools/paseo/)、[Codex 桌面端](tools/codex/) |
| [server.toml](profiles/server.toml) | Linux · 无图形界面 | [Node.js](tools/nodejs/)、[Paseo CLI 和后台服务](tools/paseo/) |

[Mihomo](tools/mihomo/) 是两端均可选择的代理工具，默认关闭。通过 Mac 上的 Paseo 操作服务器时，任务在服务器上执行，因此服务器也需要 Codex CLI 和对应的 Skills。

## 目录索引

| 目录 | 收录内容 | 分类或入口 |
| --- | --- | --- |
| [profiles/](profiles/) | 各类机器需要的工具和 Skills | 共用、MacBook、服务器 |
| [skills/](skills/) | Agent 可调用的工作流 | [开发](skills/development/) · [研究](skills/research/) · [写作](skills/writing/) · [运维](skills/operations/) |
| [tools/](tools/) | 每款软件的用途、安装指南、配置模板和验证记录 | 按软件分目录，见上方清单 |
| [sops/](sops/) | 人可以逐步执行的操作指南 | [初始化](sops/setup/) · [开发](sops/development/) · [运维](sops/operations/) · [故障排查](sops/troubleshooting/) |
| [scripts/](scripts/) | 多个任务共用的脚本 | [初始化](scripts/bootstrap/) · [同步](scripts/sync/) · [环境检查](scripts/doctor/) |
| [tests/](tests/) | 可重复执行的验收用例 | [Zsh 配置测试](tests/setup-zsh.sh) · [跨机器检查 Git 工作区](tests/README.md) |
| [docs/](docs/) | 设计决策和收录规则 | [架构与验证规则](docs/architecture.md) |

## 收录一项新内容

1. **确定位置**。Skill 使用 `skills/<分类>/<名称>/SKILL.md`，软件使用 `tools/<名称>/README.md`，SOP 使用 `sops/<分类>/<任务>.md`。仅供一个 Skill 使用的脚本随该 Skill 保存。
2. **记录来源**。写明用途、适用平台、依赖和上游版本。引入第三方内容时，先核对许可证与分发条件。
3. **按平台验证**。记录可复现的步骤和实际结果。只有在对应环境跑通用例后，才将该平台的状态从「待验证」改为「已验证」。

本仓库公开可见。示例使用虚构数据，个人配置、登录信息和代理订阅保留在仓库外。

项目使用 [MIT 许可证](LICENSE)。
