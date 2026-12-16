# kimi-code-loong64

Kimi Code CLI / Desktop 的 LoongArch64（loong64，Deepin 25 glibc 2.38）移植配方。
**本仓库只有补丁、脚本、说明；不含上游源码与二进制。** 源码树由脚本另取到 `../kimi-code/`。

- 上游：`MoonshotAI/kimi-code` `main` `22111cb`（CLI **2.10.1** / Desktop **1.7.1**）
- 移植层：本仓库 `patches/` + `scripts/`（源自原 `port/loong64-2.8.1` 分支，已固化；11 条补丁在 22111cb 全部命中）
- 11 条补丁锚点在 2.10.1 逐一校验通过（count=1），`git apply --check` 通过
- 预编译产物见 GitHub Release `loong64-2.10.1`

## 目录

```
kimi-code-loong64/
├── README.md
├── versions.env                 # 唯一版本源（提交号/Node/Electron/pnpm）
├── .gitignore
├── patches/
│   └── kimi-code-2.10.1-loong64.patch   # 11 条改动的标准 unified diff
└── scripts/
    ├── fetch-upstream.sh        # 克隆上游到 $KIMI_ROOT 并固定提交
    ├── _layout.sh / _layout.mjs # 源码树/配方根路径解析（支持 KIMI_ROOT）
    ├── 00-fetch-runtime.sh      # Node 24.22.3 / pnpm 10.33.0 / Electron 43.7.7 loong64
    ├── 01-apply-port.mjs        # 幂等补丁器（--check 审计；与 .patch 等价）
    ├── 02-install.sh            # pnpm install（--no-frozen-lockfile）
    ├── 03-build-cli.sh          # bundle + SEA 单二进制
    ├── 04-verify-cli.sh         # CLI/SEA 可运行 + 原生绑定加载
    ├── 05-inject-native-bindings.mjs  # 注入 rolldown/lightningcss/oxide loong64 .node
    ├── 06-ts6-for-plugin-dts.mjs      # plugin-dts 就近软链 TypeScript 6.0.2
    ├── 07-stage-node-pty.sh     # 落地并双运行时验证 node-pty pty.node
    ├── 08-audit-electron-api.mjs      # 扫描 Electron 43 缺失的具名导入
    ├── 09-build-desktop.sh      # renderer/native/main/bundle
    ├── 10-package-linux.mjs     # 从 unpacked 目录构造 deb + pacman
    ├── 11-smoke-desktop.sh      # 桌面 ui-ready 冒烟
    └── verify-bindings.mjs      # 逐 .pnpm 实例验证原生模块可加载
```

## 依赖

```
宿主：git curl python3 node（跑补丁脚本） qemu-loongarch64（如需交叉）
龙芯机：node 24.22.3 pnpm 10.33.0 electron 43.7.7 dpkg-deb bsdtar zstd
```

## 复现

```bash
cd kimi-code-loong64
./scripts/fetch-upstream.sh                        # -> recipes/kimi-code
export KIMI_ROOT=/path/to/kimi-code               # 可选，默认 recipes/kimi-code

./scripts/00-fetch-runtime.sh
node scripts/01-apply-port.mjs --check            # 审计，PENDING 不返回非零
node scripts/01-apply-port.mjs                    # 或: git -C "$KIMI_ROOT" apply ../kimi-code-loong64/patches/kimi-code-2.10.1-loong64.patch
./scripts/02-install.sh
node scripts/05-inject-native-bindings.mjs
node scripts/06-ts6-for-plugin-dts.mjs
./scripts/07-stage-node-pty.sh
./scripts/03-build-cli.sh && ./scripts/04-verify-cli.sh
node scripts/08-audit-electron-api.mjs
./scripts/09-build-desktop.sh all
node scripts/10-package-linux.mjs
./scripts/11-smoke-desktop.sh
```

本地已有 Electron 时跳过下载：

```bash
# 把已校验 electron 放到 opt/electron-v43.7.7-linux-loong64/ 与 ~/.cache/electron/node-v43.7.7-headers/
KIMI_ELECTRON_LOCAL=1 ./scripts/00-fetch-runtime.sh
```

`pnpm install` 会清掉注入的 `.node` 与软链，install 后必须重跑 `05`、`06`、`07`。

## 补丁要点（11 条）

```
CLI
├─ sea-supported-target-loong64   native-deps.mjs 白名单加 linux-loong64
├─ sea-target-loong64             loong64 跳过 clipboard/pi-tui 原生资产
└─ pi-tui-arch-guard              native-platform.ts 承认 loong64，走 JS 回退
Desktop
├─ electron-43-loong64            45.1.0 -> 43.7.7（官方无 loong64 预编译）
├─ desktop-linux-target-dir       AppImage/deb/rpm -> dir（龙芯无 fpm）
├─ clipboard-item-import-43       Electron 43 无 ClipboardItem 具名导出
├─ clipboard-writeimage-43        clipboard.writeImage(nativeImage)
├─ desktop-electron-dist          KIMI_ELECTRON_DIST 用本地已校验 dist
└─ builder-loong64-overrides      electron-builder/app-builder-lib/builder-util -> @loongdotjs
Workspace
├─ supported-arch-loong64         pnpm 解析 loong64 平台包
└─ plugin-dts-no-yuku             钉 0.26.0，绕开无 loong64 的 yuku-core
```

## 产物

```
$KIMI_ROOT/apps/kimi-code/dist-native/bin/linux-loong64/kimi   # SEA，LoongArch ELF
$KIMI_ROOT/apps/desktop/dist-app/linux-loong64-unpacked/        # Electron dir
$KIMI_ROOT/apps/desktop/dist-app/*_loong64.deb
$KIMI_ROOT/apps/desktop/dist-app/*-loong64.pkg.tar.zst
```

版本随上游源码树的 `package.json` 动态读取，配方不写死产物文件名。
