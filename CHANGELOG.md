# 更新日志

本项目版本由 `package.json`、`src-tauri/Cargo.toml`、`src-tauri/tauri.conf.json` 三处同步维护；首个公开标签为 v0.8.8。

## v0.9.0

- Linux 同源跨系统适配落地：同一源码树构建出 Windows 与 Linux 两个桌面程序，版本号恒等、行为等价；本节条目为各实施单元落地面凝练。
- 仓库行尾策略基线：新增 `.gitattributes` 显式声明——源码文本族 LF 归一，二进制族与 Windows 批处理族分别标注。
- pdfium 动态库定位跨系统适配：库文件名按目标平台解析（Windows `pdfium.dll`／Linux `libpdfium.so`），候选目录链增补 Linux 打包落位，用户可见提示语随平台命名；库缺失时文本提取降级路径保持不变。
- 打包配置分平台：新增 `src-tauri/tauri.linux.conf.json` 平台合并件，Linux 侧打包目标＝AppImage 与 deb、随包资源＝libpdfium.so 与许可文本；Windows 主配置现值保持不变。
- Linux 系统依赖声明与自举入口：新增 `docs/linux系统依赖与目标槽声明.md` 三类逐项依赖表；新增 `scripts/bootstrap-win.ps1` 与 `scripts/bootstrap-linux.sh` 双形态自举入口（依赖探测→缺失自动安装→全量自检→GATE-BOOTSTRAP 判据串）。
- CI 双平台矩阵：追加 rust-linux job（check→test→build，末步输出 GATE-CI-LINUX 判据）与 package-linux 打包步（workflow_dispatch 触发，产出 AppImage 与 deb 构件上传 artifact）。
- Linux 拖放导入适配：平台合并件 Linux 侧启用窗口拖放接管（抑制 WebKitGTK 内核默认「拖入即导航」行为），新增 `import_dropped_paths` 命令将拖入文件/目录复制到导入目录后走常规扫描流程；Windows 侧拖放链保持不变（`tauri.conf.json` 主配置零改动）。
- README 多语言切换机制：README 双件归一为 `README.md` / `README.zh.md`（ISO 639-1 码），顶部增纯 Markdown 相对链接切换行 `[English](README.md) | [中文](README.zh.md)`，双件同形保证双向可达；随库白名单同步；判据 `README-LANG-GATE`。

## v0.8.8

- 帮助窗口新增「更新历史」区块与「仓库地址」区块：13 语言包与中文基准包同步新增对应键值，更新历史条目随版本节增补。
- 帮助窗口 GitHub 仓库链接：自写 `open_url` 命令经系统默认浏览器外开，零新增依赖、零 capability 改动。
- 第三方许可归档：`licenses/` 目录落 18 件许可全文，根 `LICENSE` 第三方小节扩为 18 条，`pdfium-LICENSE.txt` 更正为 PDFium 官方 BSD-3-Clause 全文。
- 仓库地址与作者登记：README 双件与用户手册去「TBD／待定」，`package.json` author 与 `LICENSE` 版权行统一为 `liyonghe-liyonghe`。
- README 双说明文件长期化：图片引用改相对路径、中文版补「特性」节、悬空引用清理、发布白名单补 `README cn.md` 与 `licenses` 两条、双件附维护说明。

## v0.8.7

- 异构文档统一转换：PDF/DOC/DOCX/WPS/ODT/ODP/PPT/PPTX/RTF/MD/TXT/HTML 等格式编排为单文件 HTML 手册；PDF 逐页保真渲染，动态库缺失时降级文本提取。
- 多编码宽容解码：19 种编码候选配合汉字/假名/谚文门控，旧编码文档自动还原。
- 离线单文件分发：图片、样式、脚本、文档全部内嵌，导出 HTML 断网可看。
- 导航结构可视化编排：拖拽分组、排序、改名、右键菜单与实时预览。
- 缺件自动补齐：本地资源缺失时自动搜索已记目录，兜底弹窗选择来源文件夹。
- 多语言界面：13 种界面语言（含阿拉伯语 RTL）；界面与增量辅助控件多语，页面正文语种由素材决定。
- rayon 并行处理页面转换与媒体解码。
- 发布工程化：MIT 许可、README/用户手册、随库白名单与排除清单、GitHub 资产装配脚本。

> 更早版本的逐条变更无可回读证据，按实证口径不补写；如需完整历史由维护者后续登记。
