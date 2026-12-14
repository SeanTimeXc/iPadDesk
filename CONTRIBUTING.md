# Contributing · 参与贡献

English and Simplified Chinese are both welcome. For a bug, use the [issue form](https://github.com/SeanTimeXc/iPadDesk/issues/new/choose). For a privacy or security problem, follow [SECURITY.md](SECURITY.md).

欢迎使用中文或英文提交反馈。普通问题请使用 [Issue 表单](https://github.com/SeanTimeXc/iPadDesk/issues/new/choose)。隐私或安全问题请先阅读[安全说明](SECURITY.md)。

## Local checks · 本地检查

Use macOS and Apple Command Line Tools. Build and test in a disposable checkout. These commands do not install the app or start a Sidecar session.

在装有苹果命令行工具的 macOS 上执行以下命令。检查不会安装应用或启动随航。

```sh
make check
git diff --check
```

| Target | What it runs | 用途 |
| --- | --- | --- |
| `make test` | State tests, simulated sessions and translation checks | 状态、模拟会话及中英文文案检查 |
| `make build` | Build and verify the ad hoc signature | 构建应用并校验本机签名 |
| `make check` | Run both targets | 运行上述两项 |
| `make clean` | Remove generated files under build/ | 清理项目构建目录 |

## Pull requests · 提交变更

1. Keep each change focused and explain the user-visible behavior. For larger features, start with an issue.
2. Add a regression test for behavior changes. Update both languages for new menu items and instructions.
3. Report the checks you ran. For USB, display, sleep or login changes, include [hardware results](docs/guide.md#hardware-test-checklist) or clearly mark them untested.
4. Keep generated apps, local preferences, device identifiers, account details and raw logs out of Git. Preserve the dependency-free runtime.

1. 一次解决一个问题，解释用户能观察到的变化。较大的新功能建议先开 Issue 讨论。
2. 修改行为时补充回归测试。菜单和说明同步维护中英文。
3. 写清已运行的检查。涉及 USB、显示、休眠或登录时，附上[真机结果](docs/guide.zh-CN.md#真机检查清单)，或注明未测试。
4. 不提交编译产物、本机偏好、设备标识、账户信息和原始日志。保持运行时无第三方依赖。

See [architecture notes](docs/architecture.md) for the pairing and pause rules. Contributions are distributed under the project's [MIT license](LICENSE).

配对和暂停规则见[工作原理](docs/architecture.md)。贡献代码随项目使用 [MIT 许可证](LICENSE) 分发。
