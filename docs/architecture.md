# 架构与验证规则

[仓库首页](../README.md)列出了当前目录和工具。本文说明如何组合机器清单、维护共用 Skills 和判断一项内容是否已验证。已提供独立的 [Zsh 配置脚本](../scripts/bootstrap/setup-zsh.sh)，整机安装和同步仍在规划中。

## 机器清单

[common.toml](../profiles/common.toml) 记录两端共用的工具和 Skills。[macbook.toml](../profiles/macbook.toml) 和 [server.toml](../profiles/server.toml) 只列出各自需要追加的工具。

| 字段 | 约定 |
| --- | --- |
| `extends` | `"common"` 表示先读取共用清单，再合并当前清单。这是本仓库的约定，TOML 本身不会执行合并。 |
| `os`、`arch` | 表示操作系统和架构。服务器先在 Linux x86_64 验证，清单暂不限制架构。 |
| `tools` | 目标软件标识，合并时保留两份清单中的条目并去重。桌面端与 CLI 可同时存在。 |
| `skills` | 共用 Skill 的目录名，首次收录前为空。 |
| `optional_tools` | 供本机按需选择的工具，默认不启用。 |

例如 MacBook 同时使用共用清单的 `codex-cli` 和机器清单的 `codex-desktop`。服务器使用 `paseo-cli` 管理后台服务。[Paseo Desktop 自带后台服务](https://paseo.sh/docs)，[运行 Codex 的主机需要安装 Codex CLI](https://paseo.sh/docs/supported-providers/codex)。远程连接方式参见 [Paseo 安全说明](https://paseo.sh/docs/security)。

## 共用 Skills 的同步方案

1. 自有 Skill 随仓库版本发布。第三方 Skill 记录上游地址、许可证、子目录和固定提交。先审查指令、脚本、网络访问与权限，再列入共用清单。
2. 每台机器选择同一份已验证的发布版本。将选中的 Skill 逐个链接到执行账号的 `~/.agents/skills/<名称>`，目标指向固定版本的快照。遇到本仓库未管理的同名项，报告冲突并保留原件。[Codex 支持用户级目录和符号链接](https://learn.chatgpt.com/docs/build-skills)。
3. 比较两端的名称、版本和内容摘要，再用[同一条任务](../tests/README.md)检查实际调用。共用 Skill 缺依赖时报告缺失项。仅适用于某个平台的 Skill 单独选配。
4. 更新前预览差异，保留上一次快照供回退。由 [Paseo 自行刷新的 Skills](https://paseo.sh/docs/skills) 只交给一个来源管理，避免重复安装。

## 什么算已验证

工具清单描述准备采用的软件。验证结果保存在每个条目旁，按平台、版本和场景分别记录。新版本先标记为「待验证」，历史结果保留原来的适用范围。

| 字段 | 需要记录的内容 |
| --- | --- |
| 来源与版本 | 上游地址、许可证、版本号或提交 |
| 平台与日期 | 操作系统、架构、验证日期 |
| 场景与证据 | 前置条件、操作步骤、预期结果、脱敏后的实际结果 |
| 权限与回退 | 所需权限、可能的改动、恢复或卸载方法 |
| 状态 | 待验证、已验证、已停用 |

例如，`paseo --version` 成功仅说明 CLI 可执行。要验证远程工作流，还需从 Mac 发起任务，确认服务器加载了预期的 Skill，并核对结果。代理工具同样需要分别检查可执行性和实际连通性。

## 如何拆分一项工作流

以「检查 Agent 环境」为例，SOP 说明何时检查、预期结果和故障处理。脚本执行可重复的检查。Skill 指导 Agent 选择检查项并解释结果。多个任务共用同一个脚本入口，避免复制多份命令。

公开文档和测试只使用脱敏样例。个人机器清单、登录缓存、配对链接和代理订阅留在仓库外。
