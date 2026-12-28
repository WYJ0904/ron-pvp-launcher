# RoN PVP Launcher v1.0.0

适用 Ready or Not v1.6.1 The Fifth Gate（Steam Build 27084019）和 RE-UE4SS v4.0.0-29。现有的 Simple Blueprint Loader 可继续使用。

主菜单的「任务编辑器」下方会显示 **PVP**。点击后进入原版任务编辑器的好友房。选择地图和任务版本，或点「新建任务版本」，将打开「高级 → 任务」。在这里按需打开「在 PvP 模式下进行任务」，再用游戏原有的设置和联机功能。

首次使用时，MOD 会在警局自动调用原版的三杯咖啡彩蛋。游戏将解锁记录写入自己的玩家存档。以后打开 PVP 无需重复解锁。

## 安装和卸载

退出游戏后，把 ZIP 里的 `ReadyOrNot` 文件夹解压到 Steam 的 `Ready Or Not` 游戏根目录。最终应有 `ReadyOrNot\Binaries\Win64\ue4ss\Mods\RoNPVPLauncher\Scripts\main.lua`。安装包使用独立的 `RoNPVPLauncher` 文件夹。

卸载时退出游戏，移除 `ue4ss\Mods\RoNPVPLauncher` 文件夹。下次启动会恢复原版主菜单。游戏存档中的原版咖啡彩蛋记录按游戏规则保留。

联机入口是原版好友房。这个 MOD 只为安装者添加本地菜单，客机加入时仍适用游戏和现有 MOD 的联机规则。

## Standalone · 独立版

[下载 v1.0.0](https://github.com/WYJ0904/ron-pvp-launcher/releases/tag/v1.0.0) · [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9558) · [English](README_EN.txt) · [日本語](README_JA.txt)

安装前请先在正版游戏中单独配置 [RE-UE4SS](https://github.com/UE4SS-RE/RE-UE4SS)。本仓库提供完整独立版 Lua 源码，无需服务端、数据库或登录配置。请先备份存档。

在仓库根目录执行 python package.py（Python 3.10+）。安装到隔离测试副本，验证主菜单、好友房和任务设置。tests/launcher-smoke.lua 是可选的 UE4SS 游戏内测试脚本，可作为单独测试 Mod 的 Scripts/main.lua 启动，会操作测试菜单，仅用于一次性测试档。发行包不加载它。


## 许可与贡献

Original software by WYJ0904 — [https://www.thewyj.uk](https://www.thewyj.uk)

Copyright © 2026 WYJ0904. 原创软件采用 [AGPL-3.0-only](LICENSE)，允许个人使用、商用、修改与分发，无额外授权费。保留作者与版权声明，不歪曲来源。在适用的法律声明中保留一处可点击的署名。分发和通过网络提供修改版服务时，请按许可证提供对应源码。详见 [NOTICE](NOTICE) 与[署名示例](ATTRIBUTION.md)。

[第三方声明](THIRD_PARTY_NOTICES.md) · [贡献](CONTRIBUTING.md) · [私下报告漏洞](SECURITY.md)
