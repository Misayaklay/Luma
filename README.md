# Luma 1.11.0

[下载 Luma 1.11.0（DMG）](https://github.com/Misayaklay/Luma/releases/download/v1.11.0/Luma-1.11.0-macOS-universal.dmg) · [SHA-256](https://github.com/Misayaklay/Luma/releases/download/v1.11.0/Luma-1.11.0-macOS-universal.dmg.sha256) · macOS 14+ · Apple 芯片与 Intel

Luma 专门调节 Mac 内置键盘的背光，支持 macOS 14 及以上。显示器功能已独立为 Lux。两款工具也可以直接在 Misaya 的「管理组件」里分别启用。

## 使用

从磁盘映像将 Luma 拖入「应用程序」，打开设置。点菜单栏的键盘图标可以调节亮度或开关背光。隐藏图标后，可从聚焦搜索再次打开 Luma。快捷键需要「系统设置 → 隐私与安全性 → 辅助功能」授权。登录启动由你选择。

| 操作 | 默认按键 |
| --- | --- |
| 降低键盘背光 | Control + Option + 屏幕亮度减 |
| 提高键盘背光 | Control + Option + 屏幕亮度加 |
| 关闭或恢复键盘背光 | Control + Option + 数字 0 |
| 精细调节 | 调低或调高时再按 Shift |

配有内置背光键盘的 Mac 可使用此功能。亮度键指带太阳图案的按键。开启标准功能键时，可能需要同时按 Fn。每步 6.25%，微调为 1.5625%。通过 Luma 关闭背光会保存关闭前的亮度。首次在零亮度下开启且没有历史值时使用 50%。

打开 Luma 即可设置。点击操作右边的按钮，按住 Control、Option 或 Command 的组合再按主键，Esc 取消。支持亮度键、字母、数字、部分标点、方向键和 F1–F12。按键按美式键盘物理位置显示。Shift 保留给微调。工具会检查内部重复与部分系统快捷键，无法检查所有第三方应用。启用旁白时建议改用不含 Control + Option 的组合。

## 升级与构建

原版 Luma 的键盘快捷键和上次背光亮度继续保存在本机。原显示器设置保留供 Lux 首次启动时迁移。Misaya 内置版单独保存自己的设置，打开独立版期间会让出背光控制。

本地构建沿用原有固定签名，未经 Apple 公证。在开发机上用 ./test.sh 测试，用 ./package.sh 构建通用安装包。初次配置签名时使用 ./setup-local-signing.sh。背光控制依赖系统私有接口，兼容性受机型和系统版本影响。
