# 泳和-网页用户手册合成器 · Linux 系统依赖与目标槽声明

- 文档定位：Linux 同源跨系统适配 U5 交付件——环境依赖声明三类逐项表（XS-6）＋环境目标槽落位声明＋自举入口判据链（XS-11）
- 判据源：跨系统开发规范 XS-6／XS-7／XS-11／XS-12（`MEMORY_CROSSDEV.md` §5）；Tauri v2 官方前置清单（Prerequisites 页面版 2026-08-20·apt 系 9 包＋dnf 系 Fedora 名·openEuler 官方未单列，以仓库实际提供为准）
- 现值核对时刻：2026-12-03 23:05~23:55 现场实查（Windows 侧与 WSL 2 openEuler 24.03 双侧）
- 配套件：`scripts\bootstrap-win.ps1`／`scripts\bootstrap-linux.sh`（双形态自举入口）；`docs\环境目标槽-种子.json`（目标槽种子件）

## 1 进程级环境变量（三类之一）

| 变量 | 作用 | 现值核对（Windows 侧） | 现值核对（Linux 侧·WSL 2 openEuler 24.03） | 在位性要求 |
|---|---|---|---|---|
| PATH | 工具链可达 | 含 `%USERPROFILE%\.cargo\bin`，cargo 1.98.0 可达 | 自举入口启动即注入 `$HOME/.cargo/bin`；现值 cargo 1.100.1 可达 | 必需（工具链可达判据） |
| RUSTUP_HOME／CARGO_HOME | 工具链位置 | 未显式设置（rustup 缺省路径承载） | 未显式设置（rustup 缺省路径承载） | 可选显式，联动目标槽 `toolchain.rustup_home/cargo_home` |
| APPIMAGE_EXTRACT_AND_RUN | AppImage 打包／运行拍 FUSE 缺席环境预置（值=1） | 不适用（Windows 侧） | 打包拍预置项（CI 运行环境常见坑·执行态实测后定值） | 打包拍预置 |
| WEBKIT_DISABLE_DMABUF_RENDERER | webkit2gtk 渲染兼容坑候选 | 不适用 | 零预设；环境坑白名单候选条目，真机走查后定值 | 候选（带探针） |

## 2 根级散件（三类之二）

| 散件 | 落位 | 字节数 | SHA-256 | 在位性要求 |
|---|---|---|---|---|
| `libpdfium.so` | `src-tauri\resources\` | 8,287,344 | 63B70290E3E88EFF6B236A4C87CB58461B4FE9FAE56217314EEDA31AFF741479 | 构建／打包前必须随包在位（bundle.resources 承载·`src-tauri\tauri.linux.conf.json`）；库缺失时运行态 PDF 渲染走文本提取降级路径（`docs.rs` 既有降级分支） |
| `pdfium-LICENSE.txt` | `src-tauri\resources\` | 12,896 | 1FE9DEA718FBD75CF149ADAF4D8A22A4335604D964DDB76D1B45383DEC8668C9 | 必须随包在位（合规面） |
| `pdfium.dll`（Windows 侧对应散件） | `src-tauri\resources\` | 7,846,912 | 31D249B8535DD5F351AE7F4B714DC4BB1D76B6069B321A309BC99271DD65F566 | Windows 打包面同源散件 |

## 3 外部路径依赖（三类之三）

| 依赖 | 机械判据 | apt 包名（Debian/Ubuntu） | dnf 包名（Fedora 系） | openEuler 24.03 现值核对 | 要求级 |
|---|---|---|---|---|---|
| libwebkit2gtk-4.1 | `pkg-config --exists webkit2gtk-4.1` | libwebkit2gtk-4.1-dev | webkit2gtk4.1-devel | webkit2gtk4.1 2.38.2-9.oe2403 已装（provides pkgconfig(webkit2gtk-4.1)=2.38.2） | 必需（WebView 渲染核心） |
| GTK 3 | `pkg-config --exists gtk+-3.0` | libgtk-3-dev | gtk3-devel | gtk3 3.24.41-2.oe2403 已装 | 必需（窗口基础） |
| Rust 工具链 | cargo/rustc 可达且版本 ≥ 本仓锁定 tauri 2.12.7 的 rust-version=1.90 | rustup 官方安装脚本入口 | rustup 官方安装脚本入口 | rustc 1.100.1（rustup 装入） | 必需 |
| C 构建工具 | gcc／make 可达 | build-essential | gcc＋gcc-c++＋make（或 c-development 组） | gcc／make 预装在位 | 必需 |
| pkg-config／curl／wget／file | 可执行件可达 | 同名包 | 同名包 | 四件全在位 | 必需（file 承担类型检测） |
| OpenSSL 开发库 | `pkg-config --exists openssl` | libssl-dev | openssl-devel | openssl-devel 1:3.0.12-47.oe2403 已装 | 官方清单项（本项目外链抓取走 rustls·非阻断） |
| librsvg | `pkg-config --exists librsvg-2.0` | librsvg2-dev | librsvg2-devel | librsvg2 2.57.1-2.oe2403 已装 | 官方清单项 |
| libxdo | `pkg-config --exists xdo` | libxdo-dev | libxdo-devel | openEuler 仓库零候选（libxdo-devel／xdotool-devel 均 0 命中） | 官方清单项（本项目未用·缺位降 WARN 非阻断） |
| appindicator | `pkg-config --exists ayatana-appindicator3-0.1` 或 `appindicator3-0.1` | libayatana-appindicator3-dev | libappindicator-gtk3-devel | libappindicator-gtk3 12.10.1-1.oe2403 已装 | 官方清单项（本项目未用托盘·非阻断） |
| 界面语言字形字体（13 语言 UI·含阿拉伯语 RTL） | `fc-list :lang=ar` 非空 | fonts-noto-core | google-noto-sans-arabic-ui-fonts／google-noto-sans-arabic-fonts／google-noto-naskh-arabic-fonts | 三包已装（2026-12-04 实测 74 条 Arabic 字形·自举入口 BEAT2/BEAT3 探测行在位） | 必需（UI 语言下拉字形·缺位 WARN 非阻断） |
| 成果检验浏览器（Linux 内打开导出 HTML） | firefox 可执行件可达 | firefox | firefox | Firefox 140.11.0esr 已装（2026-12-04·WSLg 窗口承载·`firefox <导出文件.html>` 直开成果） | 运行环境级（成果文件就地检验通道） |
| xdg-utils（xdg-open／xdg-mime 基础设施） | xdg-open／xdg-mime 可执行件可达 | xdg-utils | xdg-utils | 已装（2026-12-04·openEULER 最小环境默认无——缺位时 xdg-open 全失效＝「打开输出文件夹」零反应根因；HTML→firefox.desktop 关联已设） | 运行环境级（必需） |
| 文件管理器（对话框「Open With File Manager」与目录打开承接） | nautilus 可执行件可达 | nautilus | nautilus | nautilus 已装（2026-12-04·xdg-open 目录探针 org.gnome.Nautilus 窗口注册 PASS） | 运行环境级（对话框右键菜单激活·双击 HTML 经关联入 Firefox） |

官方前置清单对照注记：apt 系 9 包＝libwebkit2gtk-4.1-dev／build-essential／curl／wget／file／libxdo-dev／libssl-dev／libayatana-appindicator3-dev／librsvg2-dev；dnf 系＝webkit2gtk4.1-devel／openssl-devel／curl／wget／file／libappindicator-gtk3-devel／librsvg2-devel／libxdo-devel＋c-development 组；openEuler 侧 dnf 候选探测在自举入口内实现（候选 0 即播报人工安装提示·零静默）。

## 4 环境目标槽落位（XS-6）

- 分立声明：项目环境配置分「仓库真源」与「目标槽」两域——本机路径／端口／工具链位置进目标槽件（不入仓库真源·部署排除）；A 机现值零回写仓库真源。
- 种子件＝`docs\环境目标槽-种子.json`：目标槽字段骨架三组＝`toolchain`（工具链位置：rust_cargo／rustc／rustup_home／cargo_home／tauri_cli）＋`lib_search_paths`（库搜索路径：pdfium／webkit2gtk_4_1／gtk3）＋`distro`（发行版识别：id／version_id／wsl／kernel）；「待复核」横幅在位（`_banner` 横幅字段）。
- 真值件＝`docs\环境目标槽-真值.json`（人工现采复核后承载现值并撤横幅）：不入仓库真源双登记＝`.gitignore`（`docs/环境目标槽-真值.json`）＋随库装配排除清单（`github_release_manifest.json` exclude_private 与 gitignore_append 各一条）。
- 落位三步：现值优先 → 缺则种子件（带「待复核」横幅）→ 人工现采复核撤横幅。

## 5 环境坑白名单（XS-6·三态登记 XS-12）

| 条目 | 登记状态 | 探针 |
|---|---|---|
| openEuler webkit2gtk4.1 版本线 2.38.2 与 Tauri wry 构建兼容面 | 挂账 | WSL 内 cargo check／build（U7 Linux 构建拍承接） |
| libxdo openEuler 仓库零候选 | 挂账（降 WARN·本项目依赖面未用） | `cargo check --all-targets` 全通过即闭合 |
| AppImage 无 FUSE 运行环境 | 挂账 | `APPIMAGE_EXTRACT_AND_RUN=1` 实跑（U6 打包拍承接） |
| webkit2gtk DMABUF 渲染兼容 | 挂起（候选·零预设） | 真机窗口创建渲染走查（U10 冒烟承接） |

## 6 自举入口与判据链（XS-11）

- 双形态入口＝`scripts\bootstrap-win.ps1`（Windows：探测→缺装 winget 分支→自检→判据串）＋`scripts\bootstrap-linux.sh`（Linux：探测→缺装 apt/dnf 按发行版探测分支→自检→判据串）。
- 同四拍：①探测运行时与依赖 ②缺失自动装 ③全量自检 ④末行判据串。
- 末行判据串＝`GATE-BOOTSTRAP: PASS|FAIL`；退出码语义固定＝0 全过／1 闸 FAIL／2 用法错；严格串行 fail-fast，断点续跑零跳步（已装件自动跳过）。
- 文本形态＝脚本输出 ASCII／UTF-8 无 BOM／LF（仓库 `.gitattributes` 文本形态基线）；必需判据面＝pkgconfig(webkit2gtk-4.1)＋pkgconfig(gtk+-3.0)＋Rust 工具链＋C 构建工具＋随包散件两件；官方清单其余项降 WARN 非阻断。

## 7 U5 验收证据（现值登记）

1. 四件落点：声明件（本件）＋`scripts\bootstrap-win.ps1`＋`scripts\bootstrap-linux.sh`＋`docs\环境目标槽-种子.json` 全在位；bash -n 语法核与 PowerShell 语法树解析双过；两脚本 LF／无 BOM 核过。
2. Windows 侧实跑（2026-12-03 23:35）：四拍全绿，`GATE-BOOTSTRAP: PASS`（退出码 0）——cargo 1.98.0／rustc 1.98.0／WebView2 pv=153.0.4234.32／pdfium.dll 7,846,912 字节／许可文本在位。
3. Linux 侧 WSL 2 openEuler 实跑：安装拍回执＝dnf 一次性装入 gtk3-devel／libappindicator-gtk3-devel／librsvg2-devel／openssl-devel／webkit2gtk4.1-devel（日志含 `Installed:` 与 `Complete!`）＋rustup 装入 rustc 1.100.1；rpm 复核＝webkit2gtk4.1-2.38.2-9.oe2403／gtk3-3.24.41-2.oe2403／librsvg2-2.57.1-2.oe2403／libappindicator-gtk3-12.10.1-1.oe2403；零缺失路径复跑＝`nothing missing, install beat skipped` 且 `GATE-BOOTSTRAP: PASS`（退出码 0·2026-12-03 23:52；WARN 仅 xdo 降级项）。日志＝WSL 侧 `/root/u5_bootstrap_20261203.log`＋`/root/u5_bootstrap_final2_20261203.log`。
4. 环境槽：种子件「待复核」横幅在位；真值件排除双登记在位（`.gitignore`＋`github_release_manifest.json`）。
