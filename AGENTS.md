# ai-foundry 维护约定

- 先看 [README](README.md) 的目录索引。新增分类或变更机器清单时，同步更新索引和对应说明。
- 两端共用的工具和 Skills 维护在 `profiles/common.toml`。机器清单只写差异，选配项单独列出。
- Skill 放在 `skills/<分类>/<名称>/SKILL.md`，专用资源随目录保存。多个任务共用的脚本放在 `scripts/`。
- 按[验证规则](docs/architecture.md)记录来源、版本、平台、步骤和实际结果。只在实际通过的环境标记「已验证」。
- 公开示例使用虚构数据。提交前检查文档链接、TOML 语法和变更内容，避免包含本机配置、凭据或订阅链接。
