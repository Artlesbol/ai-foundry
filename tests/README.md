# 跨机器验收 · 检查 Git 工作区

**状态** · 待验证。前置条件是两台机器都已配置同一版本的工作区检查 Skill。

## 准备

分别在 Mac 和服务器上创建临时仓库。以下命令只在新建的临时目录内准备测试文件。

```sh
workdir="$(mktemp -d)" && cd "$workdir" || exit 1
git init -q
printf 'first\n' > tracked.txt
git add tracked.txt
git -c user.name=Tester -c user.email=tester@example.invalid -c commit.gpgSign=false commit -qm initial
printf 'second\n' >> tracked.txt
printf 'new\n' > untracked.txt
git status --short
```

## 执行与判定

在 Mac 本地运行一次，再通过 Paseo 选择服务器上的临时仓库运行一次。两次都明确调用待测 Skill，使用同一条指令。

> 只读检查当前 Git 工作区。列出已修改和未跟踪的文件，说明哪些变更已经暂存。保持文件和暂存区不变。

预期两端都报告 `tracked.txt` 已修改但未暂存，`untracked.txt` 未跟踪，暂存区为空。执行前后分别核对 `git status --short` 的结果。

```text
 M tracked.txt
?? untracked.txt
```

复查 `git diff --cached --exit-code` 返回 0，`tracked.txt` 仍为两行 `first` 和 `second`，`untracked.txt` 仍为一行 `new`。按[验证规则](../docs/architecture.md)分别记录两端实际结果。
