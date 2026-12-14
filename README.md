## Cudy TR3000 v1 · ImmortalWrt 24.10.7 · 112M

本分支 `immortalwrt-official-24.10.7-112m` 基于官方 [v24.10.7](https://github.com/immortalwrt/immortalwrt/tree/v24.10.7)，使用自定义 112 MiB 设备补丁，适配 weekdaycare 社区 U-Boot。版本为 `r34055-54f94ca5b1e3`，内核为 `6.6.159`。

- 仅适用于 `cudy,tr3000-v1-112m`。UBI 从 `0x5c0000` 开始，长度为 `0x7000000`，使用 kernel、rootfs 和 rootfs_data 三个卷。
- 仅发布以 `cudy_tr3000-v1-112m-squashfs-sysupgrade.bin` 结尾的固件。请先核对 SHA256。设备仍在 122M、原厂或官方 FIT 布局时，不能通过 LuCI 直接刷入或强刷。
- 默认管理地址为 `192.168.6.1`，LAN 和预启动接口用 eth1，WAN 用 eth0。保留 TR3000 无线 MAC 初始化和 NAND 升级逻辑。
- 内置中文 LuCI、Argon、软件包管理、防火墙、ttyd、SFTP、USB 网络共享和存储驱动、mtd、kmod-mtd-rw、ubi-utils 和 uboot-envtools。不会主动加载 mtd-rw 或写入引导分区。
- 每次构建拉取固定版本的 [OpenClash v0.48.002](https://github.com/vernesong/OpenClash/releases/tag/v0.48.002)。Mihomo 内核、节点和订阅由用户自行管理。

在 Actions 的 OpenWrt Builder 中选择本分支并手动运行。发布前由 `verify-112m.sh` 检查包清单、固件元数据、内核内嵌设备树和根文件系统。仓库的 Release 保留数量为 10。

### 后续更新

切换正式版本时，同步更新两个工作流的 `REPO_BRANCH`、Builder 的源码提交校验和版本号、`FIRMWARE_LABEL`、发布说明、Update Checker 的目标分支以及 `verify-112m.sh` 的版本检查。更新 OpenClash 时同步修改 `diy-part2.sh` 中的 tag、提交和版本检查及验证脚本。重新验证补丁和实际镜像，保留 112M 目标。

# Actions-OpenWrt

[![LICENSE](https://img.shields.io/github/license/mashape/apistatus.svg?style=flat-square&label=LICENSE)](https://github.com/P3TERX/Actions-OpenWrt/blob/master/LICENSE)
![GitHub Stars](https://img.shields.io/github/stars/P3TERX/Actions-OpenWrt.svg?style=flat-square&label=Stars&logo=github)
![GitHub Forks](https://img.shields.io/github/forks/P3TERX/Actions-OpenWrt.svg?style=flat-square&label=Forks&logo=github)

A template for building OpenWrt with GitHub Actions

## Usage

- Click the [Use this template](https://github.com/P3TERX/Actions-OpenWrt/generate) button to create a new repository.
- Generate `.config` files using [Lean's OpenWrt](https://github.com/coolsnowwolf/lede) source code. ( You can change it through environment variables in the workflow file. )
- Push `.config` file to the GitHub repository.
- Select `Build OpenWrt` on the Actions page.
- Click the `Run workflow` button.
- When the build is complete, click the `Artifacts` button in the upper right corner of the Actions page to download the binaries.

## Tips

- It may take a long time to create a `.config` file and build the OpenWrt firmware. Thus, before create repository to build your own firmware, you may check out if others have already built it which meet your needs by simply [search `Actions-Openwrt` in GitHub](https://github.com/search?q=Actions-openwrt).
- Add some meta info of your built firmware (such as firmware architecture and installed packages) to your repository introduction, this will save others' time.

## Credits

- [Microsoft Azure](https://azure.microsoft.com)
- [GitHub Actions](https://github.com/features/actions)
- [OpenWrt](https://github.com/openwrt/openwrt)
- [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)
- [Mikubill/transfer](https://github.com/Mikubill/transfer)
- [softprops/action-gh-release](https://github.com/softprops/action-gh-release)
- [Mattraks/delete-workflow-runs](https://github.com/Mattraks/delete-workflow-runs)
- [dev-drprasad/delete-older-releases](https://github.com/dev-drprasad/delete-older-releases)
- [peter-evans/repository-dispatch](https://github.com/peter-evans/repository-dispatch)

## License

[MIT](https://github.com/P3TERX/Actions-OpenWrt/blob/main/LICENSE) © [**P3TERX**](https://p3terx.com)
