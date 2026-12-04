# 泳和-网页/用户手册合成器

[English](README.md) | [中文](README.zh.md)

把 网页，图片，文档 等23种格式文件合成为一本 结构化分层导航HTML 手册。
图片、样式、脚本等资源全部内嵌，手机PC都可依靠浏览器，完全离线阅读。
支持13 种界面语言，支持 Windows 与 Linux 系统，基于 Tauri v2 + Rust 构建，MIT 许可

![程序主页.jpg](README-resource/程序主页.jpg)

![网页展开2.jpg](README-resource/网页展开2.jpg)

![网页折叠3.jpg](README-resource/网页折叠3.jpg)



- 版本：`0.9.0`
- 许可：MIT（见 `LICENSE`）
- 首个公开标签：`v0.9.0`
- 仓库地址：https://github.com/liyonghe-liyonghe/YongHe-Web-User-Manual-Bundler-

## 特性

- **不同格式文档统一合并成一本结构化分层导航HTML手册，导出 HTML后凭借手机电脑广泛已经存在的浏览器， 断网可看，也免去安装各种软件的麻烦
  具体格式支持：
  网页：.html .htm .mht .mhtml　
  图片：.png .jpg .jpeg .gif .webp .bmp .svg .ico　
  文档：.pdf .doc .docx .rtf .wps .odt .odp .ppt .pptx .txt .md；PDF 逐页保真渲染，动态库缺失时降级为文本提取。
- **多编码宽容解码**：19 种编码候选配合汉字/假名/谚文门控，旧编码（GBK/Big5/Shift-JIS 等）文档自动还原。
- **导航结构可视化编排**：左栏投喂目录、中栏拖拽分组排序改名、右栏实时预览。
- **缺件自动补齐**：页面引用的本地资源缺失时，自动在已记目录搜索补齐，兜底弹窗选择来源文件夹。
- **单文件离线分发**：内嵌全部资源与 http(s) 外链图片，导出 HTML 断网可看。
- **多语言界面**：13 种界面语言；界面与增量辅助控件多语，页面正文语种由素材决定，程序不翻译正文。13 种词条内嵌于 `src/i18n.js`（避免 `file://` 下 fetch 被阻止）；`src/locales/zh-CN.json` 是中文基准包的同步副本，不参与运行时加载。
- **并行处理**：rayon 按核心数并行处理页面转换与媒体解码。

## 运行

方式一（Windows）：下载 Release 附件中的可执行文件，直接运行（绿色版，无需安装）。

方式一（Linux）：下载 Release 附件中的 AppImage，赋予可执行权限后直接运行（`chmod +x YongHe-Web-User-Manual-Bundler-v0.9.0-linux-x86_64.AppImage`）；发行版缺 FUSE 时安装 `libfuse2`，或以 `APPIMAGE_EXTRACT_AND_RUN=1` 运行。另提供 deb 安装包供 Debian 系发行版使用（`sudo apt install ./YongHe-Web-User-Manual-Bundler-v0.9.0-amd64.deb`）。

方式二：从源码构建后运行（见下节）。

## 从源码构建

前置工具链：

- Rust（ edition 2021；Tauri 2.x）
- Tauri v2 桌面依赖（Windows 需 WebView2、MSVC 构建工具）
- Node.js（仅用于 npm 脚本入口；前端为原生 JS，无框架构建步骤）

步骤：

```powershell
cd src-tauri
cargo build --release
```

开发模式运行：

```powershell
cargo tauri dev
```

> `src-tauri/resources/pdfium.dll` 为 PDF 保真渲染动态库，须与可执行文件同目录部署；其许可见 `src-tauri/resources/pdfium-LICENSE.txt`。

## 测试

```powershell
cd src-tauri
cargo test
```

现查 `#[test]` 用例 50 个（分布于 `src-tauri/src/`）。

## 目录结构

```
src/                 前端（原生 JS/HTML/CSS，i18n 内嵌语言包）
src-tauri/           Rust 后端（Tauri v2）
  src/               转换、打包、MHTML、命令层
  examples/          本地测试与矩阵审计工具（非随库发布物）
  resources/         pdfium.dll 及其许可
  capabilities/      桌面权限配置
  icons/             应用图标
_tools/              测试素材生成脚本（开发辅助，非随库发布物）
```

随库白名单与排除清单见 `github_release_manifest.json` 的 `whitelist` 与 `exclude_private` 小节。

## 许可

本项目 MIT 许可，详见 `LICENSE`。第三方组件共 18 项，清单见 `LICENSE` 的 `Third-party components` 小节，许可全文归档于 `licenses/` 目录。PDF 渲染库 pdfium 采用 BSD-3-Clause，全文见 `licenses/pdfium-LICENSE.txt`（随包副本亦在 `src-tauri/resources/pdfium-LICENSE.txt`）。

### 维护说明

- 双件同增同改：任一件新增或修改章节，另一件同位同步；二级节结构与顺序保持 6 节镜像（特性/运行/从源码构建/测试/目录结构/许可）。
- 版本行双件同步：每次抬版，双件版本行与首个公开标签行一起改。
- 图片资源统一：新增配图一律落 `README-resource/`，双件一律相对路径引用，零绝对盘符路径。
- 更新历史联动：帮助弹窗更新历史键值、`CHANGELOG.md` 新节、README 双件版本行三处在抬版时一次同步。
