# Yonghe — Web Page / User Manual Synthesizer

[English](README.md) | [中文](README.zh.md)

Synthesizes web pages, images, documents, and other files — 23 formats in total — into a single structured, hierarchically navigable HTML manual.
All resources (images, styles, scripts) are fully embedded; both phones and PCs can read it completely offline through the browser they already have.
Supports 13 interface languages; available for Windows and Linux. Built on Tauri v2 + Rust, MIT licensed.

![interface.png](README-resource/interface.png)

![image-222.png](README-resource/image-222.png)

![image-333.png](README-resource/image-333.png)



- Version: `0.9.0`
- License: MIT (see `LICENSE`)
- First public tag: `v0.9.0`
- Repository URL: [YongHe-Web-User-Manual-Bundler-](https://github.com/liyonghe-liyonghe/YongHe-Web-User-Manual-Bundler-)

## Features

- **Unify documents of different formats into a single structured, hierarchically navigable HTML manual**. After exporting the HTML, view it offline on phones or PCs using the browsers already installed everywhere — no need to install various software.
  Supported formats:
  Web pages: .html .htm .mht .mhtml
  Images: .png .jpg .jpeg .gif .webp .bmp .svg .ico
  Documents: .pdf .doc .docx .rtf .wps .odt .odp .ppt .pptx .txt .md; PDFs are rendered page-by-page with full fidelity, falling back to text extraction when the dynamic library is missing.
- **Tolerant multi-encoding decoding**: 19 encoding candidates combined with Han/Kana/Hangul gating automatically restores documents in legacy encodings (GBK/Big5/Shift-JIS, etc.).
- **Visual navigation structure editing**: feed the table of contents in the left pane, drag to group/reorder/rename in the middle pane, live preview in the right pane.
- **Automatic missing-asset completion**: when local resources referenced by a page are missing, the app automatically searches recorded directories to fill them in, with a fallback dialog to choose a source folder.
- **Single-file offline distribution**: embeds all assets plus http(s) external images; the exported HTML works offline.
- **Multilingual interface**: 13 interface languages; the UI and incremental auxiliary controls are multilingual, while the language of page content is determined by the source material — the program does not translate body text. All 13 language packs are embedded in `src/i18n.js` (to avoid fetch being blocked under `file://`); `src/locales/zh-CN.json` is a synchronized copy of the Chinese baseline pack and is not loaded at runtime.
- **Parallel processing**: rayon parallelizes page conversion and media decoding across CPU cores.

## Running

Option 1 (Windows): Download the executable from the Release attachments and run it directly (portable build, no installation required).

Option 1 (Linux): Download the AppImage from the Release attachments, make it executable (`chmod +x YongHe-Web-User-Manual-Bundler-v0.9.0-linux-x86_64.AppImage`) and run it; if your distribution lacks FUSE, install `libfuse2` or run it with `APPIMAGE_EXTRACT_AND_RUN=1`. A .deb package is also provided for Debian-family systems (`sudo apt install ./YongHe-Web-User-Manual-Bundler-v0.9.0-amd64.deb`).

Option 2: Build from source and run (see the next section).

## Building from Source

Prerequisites:

- Rust (edition 2021; Tauri 2.x)
- Tauri v2 desktop dependencies (Windows requires WebView2 and MSVC build tools)
- Node.js (only for npm script entry points; the frontend is vanilla JS with no framework build step)

Steps:

```powershell
cd src-tauri
cargo build --release
```

Run in development mode:

```powershell
cargo tauri dev
```

> `src-tauri/resources/pdfium.dll` is the dynamic library for PDF fidelity rendering and must be deployed in the same directory as the executable; its license is in `src-tauri/resources/pdfium-LICENSE.txt`.

## Testing

```powershell
cd src-tauri
cargo test
```

There are currently 50 `#[test]` cases (in `src-tauri/src/`).

## Directory Structure

```
src/                 Frontend (vanilla JS/HTML/CSS, i18n with embedded language packs)
src-tauri/           Rust backend (Tauri v2)
  src/               Conversion, packaging, MHTML, command layer
  examples/          Local test and matrix audit tools (not shipped with the library)
  resources/         pdfium.dll and its license
  capabilities/      Desktop permission configuration
  icons/             Application icons
_tools/              Test asset generation scripts (development aid, not shipped with the library)
```

The ship whitelist and exclusion list are defined in `github_release_manifest.json` (`whitelist` and `exclude_private`).

## License

This project is MIT licensed; see `LICENSE` for details. Third-party components (18 items) are listed in the `Third-party components` section of `LICENSE`, with full license texts archived in the `licenses/` directory. The PDF rendering library pdfium is BSD-3-Clause licensed; its full text is in `licenses/pdfium-LICENSE.txt` (also bundled at `src-tauri/resources/pdfium-LICENSE.txt`).

### Maintenance

- The two README files are kept in sync: any section added or changed in one is mirrored in the other at the same position, with the same six top-level sections in the same order (Features / Running / Building from Source / Testing / Directory Structure / License).
- Version lines in both files are updated together on every version bump, including the first public tag line.
- New screenshots are stored under `README-resource/` and referenced by relative paths only; absolute drive paths are never used.
- On each version bump, the help-window update-history key, the new `CHANGELOG.md` section, and the version lines in both README files are updated together.
