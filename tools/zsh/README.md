# Zsh

共用清单标识为 `zsh`。MacBook 和 Linux 服务器都可以使用[配置脚本](../../scripts/bootstrap/setup-zsh.sh)。

## 安装

在仓库根目录用目标账号运行。安装系统软件时，脚本会按需调用 `sudo`。切换登录 Shell 时，`chsh` 可能要求输入当前账户的密码。

```bash
./scripts/bootstrap/setup-zsh.sh
```

切换在下次登录时生效。SSH 用户可保留原会话，另开连接确认。若终端软件指定了固定启动命令，请将其设为使用默认登录 Shell。

希望保留当前登录 Shell 时，运行以下命令，退出试用时输入 `exit`。

```bash
./scripts/bootstrap/setup-zsh.sh --no-chsh
zsh
```

脚本优先使用已有的 Zsh 和 Git。缺少依赖时，macOS 使用已安装的 Homebrew，Linux 支持 APT、DNF 和 Pacman。首次下载以下组件需要能访问 GitHub。

| 组件 | 用途 | 新安装使用的版本 |
| --- | --- | --- |
| [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) | 配置框架、提示符和 Git 插件 | [8e3f188](https://github.com/ohmyzsh/ohmyzsh/commit/8e3f188f0163b652e8c899bc47aae5ba66cfce45) |
| [zsh-completions](https://github.com/zsh-users/zsh-completions) | 扩展 Tab 补全规则 | 0.36.0 |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | 根据历史命令显示建议，按右方向键接受 | v0.7.1 |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | 输入时高亮命令和参数 | 0.8.0 |

## 对现有配置的影响

- 默认安装到 `~/.oh-my-zsh` 和其中的 `custom/plugins/`。使用自定义路径时，运行前导出 `ZSH`、`ZSH_CUSTOM` 或 `ZDOTDIR`。已安装的组件直接复用，脚本不会自动升级它们。
- 默认修改 `~/.zshrc`。脚本在原配置前加入补全路径，在末尾加载尚未启用的组件。个人设置放在两段 `ai-foundry` 标记区之外。若配置是符号链接，脚本修改链接目标，保留链接本身。
- 写入前检查语法。已有内容发生变化时，原文件备份到同目录的 `<原文件名>.ai-foundry.bak.<随机后缀>`，实际路径会打印在终端中。配置未变化时不再生成备份。
- 切换时只选用 `/etc/shells` 中已有的可执行 Zsh。切换失败时保留已经完成的配置，可在交互终端按提示重试。

## 验证与回退

重新登录后运行 `echo "$SHELL"` 和 `echo "$ZSH_VERSION"`，确认登录 Shell 路径指向 Zsh，当前会话也在运行 Zsh。输入 `git che` 后按 Tab 检查补全。执行一条命令后重新输入开头几个字符，检查历史建议和高亮。

已安装 Git 和 Zsh 的环境可运行 [配置测试](../../tests/setup-zsh.sh)。测试使用临时主目录和真实上游组件，需要联网，跳过登录 Shell 切换。

```bash
bash tests/setup-zsh.sh
```

| 平台 | 状态 | 结果 |
| --- | --- | --- |
| Ubuntu 26.04 x86_64，Zsh 5.9，2026-12-12 | 已验证 | 隔离环境中通过 APT 安装并用 `chsh` 切换测试账号。在交互终端验证语法高亮、右方向键接受历史建议和 Tab 补全。重复运行无额外备份。 |
| macOS Apple Silicon、其他 Linux 发行版 | 待验证 | 尚未在对应平台实测。 |

回退时用 `chsh -s` 加上安装时打印的原登录 Shell 路径，例如 `chsh -s /bin/bash`。恢复备份前先检查后续个人修改，也可以只移除两段 `ai-foundry` 标记及其中的内容。重新登录验证后，再按需清理本次新装的组件。
