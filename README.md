<p align="center"><img src="docs/icon.png" alt="Codex Vista 双环图标" width="100"></p>

# Codex Vista

在 macOS 菜单栏里查看 Codex 和 Antigravity 的剩余额度、重置时间与当前账号。点击其他账号后，先确认再切换。

[下载 Mac 版](https://github.com/shixl224/codex-vista/releases/latest) · [致谢](ACKNOWLEDGEMENTS.md) · [MIT 许可证](LICENSE)

| 浅色模式 | 深色模式 |
| :---: | :---: |
| ![浅色模式下的菜单栏面板](docs/light.png) | ![深色模式下的菜单栏面板](docs/dark.png) |

上图使用虚构账号和测试数据。

## 安装

发布的 ZIP 适用于 **Apple Silicon Mac，macOS 14 或更高版本**。解压后，将 `Codex Vista.app` 拖入「应用程序」，打开后点击菜单栏里的双环图标。

这是本地临时签名构建，未使用 Apple Developer ID 签名，也未经过 Apple 公证。macOS 可能阻止打开从网上下载的版本。可以先核对发布页的 SHA-256，或审阅源码后自行构建。

## 使用

- **查看额度**　进度条显示剩余比例。支持 5 小时和 7 天窗口，实际显示取决于服务返回的数据。右键点击面板可以隐藏或恢复额度。
- **识别账号**　浅蓝底色标记当前账号。进入「管理账号」点击铅笔即可设置昵称。
- **切换账号**　先保存工作并等待正在运行的任务结束。切换 Codex 账号会尝试关闭并重新打开桌面客户端，原有会话能否继续取决于客户端和账号。切换 Antigravity 账号适用于 CLI。
- **从原版切换**　Vista 沿用 Codex Account Switcher 的本地账号和设置。原版运行时，Vista 会先进入只读预览。点击右上角的眼睛，按提示退出原版并启用管理。如果只想试用，保持只读即可。
- **依赖**　Codex 需要可用的 Codex CLI 或包含 CLI 的桌面端。Antigravity 需要支持 `login` 与 `usage --json` 的 CLI。CodexBar 为可选项，未检测到本地图标时会使用系统符号。

## 数据与更新

账号、登录信息、设置和用量缓存在本机保存。管理模式会读取和更新本地登录状态，并通过相应服务查询用量。请勿公开账号目录、认证文件或带有真实邮箱的截图。Vista 与原版共享数据，请避免并行管理，同步修改和删除账号会影响原版。

本版没有自动更新功能。新版本会在 [Releases](https://github.com/shixl224/codex-vista/releases) 发布。

## 从源码构建

需要 Swift 6.2 或更新版本、macOS SDK 和 Xcode 或相应的 Command Line Tools。在仓库根目录运行以下命令。

```sh
zsh scripts/vista-build.sh
zsh scripts/run-tests.sh
```

应用输出到 `dist/Codex Vista.app`，默认按当前 Mac 的架构编译。仓库提供 macOS 版，未打包 Windows 客户端。

## 致谢

特别感谢 [Zhao Liu（liuzhao1225）](https://github.com/liuzhao1225) 和 [Codex Account Switcher](https://github.com/liuzhao1225/codex-account-switcher) 的所有贡献者。原作的账号切换、额度查询和简洁布局构成了 Vista 的基础。

本项目从 [v0.2.7](https://github.com/liuzhao1225/codex-account-switcher/tree/v0.2.7) 独立修改而来，保留原作的 MIT 版权声明。感谢 [CodexBar](https://github.com/steipete/CodexBar) 提供可在本机使用的图标资源。详见[完整致谢](ACKNOWLEDGEMENTS.md)。

---

**English** · Codex Vista is a compact, independent macOS menu bar adaptation of Codex Account Switcher v0.2.7. Check remaining quotas and reset times, rename accounts, or switch after confirmation. The original app and Vista use the same local account store. Vista starts in read-only mode while the original app is running. The Apple Silicon download is ad-hoc signed and has no Apple notarization. Build from source with Swift 6.2+ using the commands above.
