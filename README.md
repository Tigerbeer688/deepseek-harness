# dsh-profile-config

本机 DSH（DeepSeek Harness）运行时的**配置快照**：profile 组合、压缩策略与启动脚本。
目的是让这些原本散落在 `~/.dsh` 下、没有任何版本历史的文件，改动有据可查、可回滚、可迁移到另一台机器。

## 收录范围

| 路径 | 来源 | 作用 |
| --- | --- | --- |
| `start-dsh-rc4.bat` | `~/.dsh/start-dsh-rc4.bat` | 当前 rc4 profile 启动脚本：日志追加 + 10 MB 轮转 + V8 堆上限 |
| `profiles/rc4/cordis.patch.yml` | `~/.dsh/profiles/rc4/cordis.patch.yml` | 当前宿主侧全部补丁：压缩策略、模型路由、preset 覆盖、插件配置 |
| `profiles/rc4/package.json` | `~/.dsh/profiles/rc4/package.json` | 当前 profile 依赖与 bundle 列表 |
| `profiles/rc4/cordis.yml` | `~/.dsh/profiles/rc4/cordis.yml` | 根入口（空列表，由 patch 组合） |
| `profiles/web/*`、`start-dsh.bat` | 历史 web profile（0.2.0-rc.2 快照） | 保留以便回滚 |

## 当前状态（2026-12-25）

- 运行版本：`0.3.0-rc.4`（源码 `C:\dsh-upgrade-rc4`，分支 `rc4-local-patches` + 2 个本地补丁）
- 默认 profile：`rc4`
- 启动脚本：`--max-old-space-size=2048`，日志 `dsh-boot.log` 追加、超 10 MB 轮转为 `dsh-boot.prev.log`
- `cordis.patch.yml` 中只有 `apiKeyEnv: DEEPSEEK_API_KEY`（环境变量引用）与 `apiKey: public`（占位符），无明文密钥
- `package.json` 含本机绝对路径 `link:`（`C:/study/dsh-memory-src`、`C:/Users/Administrator/.dsh/local-plugins/dsh-llm-hub`），迁移到新机器时需改路径

## 不收录

- `sessions/`、`node_modules/`、`storages/`、`logs/`
- 任何凭据：`.env`、`*.credentials*`、`workbuddy-vault/`

## 注意

`cordis.patch.yml` 含个人化内容（persona 文本、本机绝对路径、插件清单），仓库保持私有。
