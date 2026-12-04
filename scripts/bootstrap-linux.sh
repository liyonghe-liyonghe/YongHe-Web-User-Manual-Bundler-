#!/usr/bin/env bash
# bootstrap-linux.sh - Linux bootstrap entry for the YongHe web user manual bundler project.
# Plan: U5 (Linux same-source adaptation) / spec XS-6 (env slot + deps declaration + bootstrap) / XS-11 (verdict line).
# Four beats: 1 detect -> 2 auto-install missing (apt/dnf by distro) -> 3 full self-check -> 4 verdict.
# Verdict line: "GATE-BOOTSTRAP: PASS" (exit 0) | "GATE-BOOTSTRAP: FAIL" (exit 1) | usage error (exit 2).
# Text form: ASCII only / UTF-8 no BOM / LF (repo .gitattributes baseline, U2).

set -u

SKIP_INSTALL=0
case "${1-}" in
    "") ;;
    --detect-only) SKIP_INSTALL=1 ;;
    -h|--help)
        sed -n '2,9p' "$0"
        exit 0 ;;
    *) echo "GATE-BOOTSTRAP: FAIL (usage error: unknown option '${1-}')"; exit 2 ;;
esac

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export PATH="$HOME/.cargo/bin:$PATH"
SUDO=""
[ "$(id -u)" -eq 0 ] || SUDO="sudo"

say()  { printf '%s\n' "$*"; }
beat() { say ""; say "=== BEAT $1 ==="; }

native_path() {
    local p
    p="$(command -v "$1" 2>/dev/null || true)"
    case "$p" in
        ""|/mnt/*) return 1 ;;
        *) printf '%s' "$p" ;;
    esac
}

pc_probe() { pkg-config --exists "$1" 2>/dev/null; }

opt_pc_any() {
    local n
    for n in "$@"; do
        if pc_probe "$n"; then return 0; fi
    done
    return 1
}

MISS_INSTALL=""
NO_CAND=""
WARNS=""
RUST_MISSING=0

# ---------------- BEAT 1: detect ----------------
beat "1-DETECT"

DISTRO="unknown"; DVER="unknown"
if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    DISTRO="${ID:-unknown}"; DVER="${VERSION_ID:-unknown}"
fi
say "distro  : $DISTRO $DVER"

PKG=""
if command -v apt-get >/dev/null 2>&1; then PKG="apt"
elif command -v dnf >/dev/null 2>&1; then PKG="dnf"
fi
say "pkg mgr : ${PKG:-none}"

collect_pkg() {  # $1 = candidate list (space separated); pick the first one the repo offers
    local found=""
    case "$PKG" in
        apt)
            if apt-cache show "$1" >/dev/null 2>&1; then
                MISS_INSTALL="$MISS_INSTALL $1"
            else
                NO_CAND="$NO_CAND $1"
            fi
            ;;
        dnf)
            local c
            for c in $1; do
                if dnf --quiet list available "$c" >/dev/null 2>&1; then found="$c"; break; fi
            done
            if [ -n "$found" ]; then
                MISS_INSTALL="$MISS_INSTALL $found"
            else
                NO_CAND="$NO_CAND $1"
            fi
            ;;
        *)
            NO_CAND="$NO_CAND $1"
            ;;
    esac
}

need_bin() {  # $1 binary, $2 apt pkg, $3 dnf candidate list, $4 fail tag
    if native_path "$1" >/dev/null 2>&1; then
        say "$1 : OK ($(native_path "$1"))"
    else
        say "$1 : MISSING"
        case "$PKG" in
            apt) [ -n "$2" ] && collect_pkg "$2" ;;
            dnf) [ -n "$3" ] && collect_pkg "$3" ;;
            *)   NO_CAND="$NO_CAND $1" ;;
        esac
    fi
}

need_pc() {  # $1 pc name, $2 req|opt, $3 apt pkg, $4 dnf candidate list
    if pc_probe "$1"; then
        say "pkgconfig($1) : OK"
        return 0
    fi
    say "pkgconfig($1) : MISSING"
    [ "$2" = "opt" ] && WARNS="$WARNS $1"
    case "$PKG" in
        apt) [ -n "$3" ] && collect_pkg "$3" ;;
        dnf) [ -n "$4" ] && collect_pkg "$4" ;;
        *)   NO_CAND="$NO_CAND pkgconfig($1)" ;;
    esac
    return 1
}

say "-- required --"
need_bin gcc       "build-essential" "gcc"                 "gcc"
need_bin make      "build-essential" "make"                "make"
need_bin pkg-config "pkg-config"     "pkgconf-pkg-config pkg-config" "pkg-config"
need_bin file      "file"            "file"                "file"
need_bin curl      "curl"            "curl"                "curl"
need_bin wget      "wget"            "wget"                "wget"

need_pc webkit2gtk-4.1 "req" "libwebkit2gtk-4.1-dev" "webkit2gtk4.1-devel webkit2gtk3-devel" || true
need_pc gtk+-3.0       "req" "libgtk-3-dev"          "gtk3-devel" || true

say "-- rust toolchain --"
if native_path cargo >/dev/null 2>&1; then
    say "cargo : OK ($(native_path cargo))"
else
    say "cargo : MISSING"
    RUST_MISSING=1
fi
if native_path rustc >/dev/null 2>&1; then
    say "rustc : OK ($(native_path rustc))"
else
    say "rustc : MISSING"
    RUST_MISSING=1
fi

say "-- official prerequisites, non-blocking for this project's dependency set --"
need_pc openssl                   "opt" "libssl-dev"                      "openssl-devel" || true
need_pc librsvg-2.0               "opt" "librsvg2-dev"                    "librsvg2-devel" || true
need_pc xdo                       "opt" "libxdo-dev"                      "libxdo-devel xdotool-devel" || true

# interface font coverage (Arabic glyphs for the 13-language UI dropdown) - non-blocking warn
if command -v fc-list >/dev/null 2>&1 && [ -n "$(fc-list :lang=ar 2>/dev/null | head -1)" ]; then
    say "font(lang=ar) : OK"
else
    say "font(lang=ar) : MISSING (Arabic UI glyphs)"
    WARNS="$WARNS font-ar"
    case "$PKG" in
        apt) [ -n "$(apt-cache show fonts-noto-core 2>/dev/null)" ] && collect_pkg "fonts-noto-core" ;;
        dnf) collect_pkg "google-noto-sans-arabic-ui-fonts google-noto-sans-arabic-fonts google-noto-naskh-arabic-fonts" ;;
    esac
fi
if opt_pc_any ayatana-appindicator3-0.1 appindicator3-0.1; then
    say "pkgconfig(appindicator3) : OK"
else
    say "pkgconfig(ayatana-appindicator3-0.1|appindicator3-0.1) : MISSING"
    WARNS="$WARNS appindicator3"
    case "$PKG" in
        apt) [ -n "$(apt-cache show libayatana-appindicator3-dev 2>/dev/null)" ] && collect_pkg "libayatana-appindicator3-dev" ;;
        dnf) collect_pkg "libappindicator-gtk3-devel libappindicator-devel" ;;
    esac
fi

say "-- bundled loose files --"
if [ -f "$ROOT/src-tauri/resources/libpdfium.so" ]; then
    say "libpdfium.so        : OK"
else
    say "libpdfium.so        : MISSING"
    WARNS="$WARNS libpdfium.so"
fi
if [ -f "$ROOT/src-tauri/resources/pdfium-LICENSE.txt" ]; then
    say "pdfium-LICENSE.txt  : OK"
else
    say "pdfium-LICENSE.txt  : MISSING"
    WARNS="$WARNS pdfium-LICENSE.txt"
fi

# ---------------- BEAT 2: auto-install missing ----------------
beat "2-INSTALL"

if [ "$SKIP_INSTALL" -eq 1 ]; then
    say "detect-only mode: no auto-install performed"
elif [ -z "${MISS_INSTALL// }" ] && [ "$RUST_MISSING" -eq 0 ]; then
    say "nothing missing, install beat skipped"
else
    if [ -n "${NO_CAND// }" ]; then
        say "no repo candidate (manual step if required):$NO_CAND"
    fi
    MISS_INSTALL="$(printf '%s\n' $MISS_INSTALL | sort -u | tr '\n' ' ' | sed 's/^ //;s/ $//')"
    if [ -n "${MISS_INSTALL// }" ]; then
        if [ "$PKG" = "apt" ]; then
            say "apt-get update + install:$MISS_INSTALL"
            $SUDO apt-get update -y >/dev/null 2>&1 || say "apt-get update returned nonzero (continuing)"
            $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y $MISS_INSTALL
        elif [ "$PKG" = "dnf" ]; then
            say "dnf install:$MISS_INSTALL"
            $SUDO dnf install -y $MISS_INSTALL
        else
            say "no supported package manager; manual install required for:$MISS_INSTALL"
        fi
    fi
    if [ "$RUST_MISSING" -eq 1 ]; then
        say "installing rust toolchain via rustup (official script, minimal profile) ..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal
        if [ -f "$HOME/.cargo/env" ]; then
            # shellcheck disable=SC1091
            . "$HOME/.cargo/env"
        fi
        export PATH="$HOME/.cargo/bin:$PATH"
    fi
fi

# ---------------- BEAT 3: full self-check ----------------
beat "3-SELFCHECK"
SELFFAIL=""

for b in gcc make pkg-config file; do
    if native_path "$b" >/dev/null 2>&1; then
        say "$b : OK"
    else
        say "$b : MISSING"
        SELFFAIL="$SELFFAIL $b"
    fi
done
if native_path curl >/dev/null 2>&1 || native_path wget >/dev/null 2>&1; then
    say "curl-or-wget : OK"
else
    say "curl-or-wget : MISSING"
    SELFFAIL="$SELFFAIL curl-or-wget"
fi

for n in webkit2gtk-4.1 gtk+-3.0; do
    if pc_probe "$n"; then
        say "pkgconfig($n) : OK"
    else
        say "pkgconfig($n) : MISSING"
        SELFFAIL="$SELFFAIL pkgconfig($n)"
    fi
done

if opt_pc_any openssl; then
    say "pkgconfig(openssl) : OK"
else
    say "pkgconfig(openssl) : MISSING (official list item, non-blocking)"
    WARNS="$WARNS openssl"
fi
if opt_pc_any librsvg-2.0; then
    say "pkgconfig(librsvg-2.0) : OK"
else
    say "pkgconfig(librsvg-2.0) : MISSING (official list item, non-blocking)"
    WARNS="$WARNS librsvg-2.0"
fi
if opt_pc_any xdo; then
    say "pkgconfig(xdo) : OK"
else
    say "pkgconfig(xdo) : MISSING (official list item, non-blocking)"
    WARNS="$WARNS xdo"
fi
if [ -n "$(fc-list :lang=ar 2>/dev/null | head -1)" ]; then
    say "font(lang=ar) : OK"
else
    say "font(lang=ar) : MISSING (non-blocking)"
    WARNS="$WARNS font-ar"
fi
if opt_pc_any ayatana-appindicator3-0.1 appindicator3-0.1; then
    say "pkgconfig(appindicator3) : OK"
else
    say "pkgconfig(ayatana-appindicator3-0.1|appindicator3-0.1) : MISSING (official list item, non-blocking)"
    WARNS="$WARNS appindicator3"
fi

CP="$(native_path cargo || true)"
if [ -n "$CP" ]; then
    say "cargo : OK ($CP)"
    "$CP" --version | sed 's/^/        /'
else
    say "cargo : MISSING"
    SELFFAIL="$SELFFAIL cargo"
fi
RP="$(native_path rustc || true)"
if [ -n "$RP" ]; then
    say "rustc : OK ($RP)"
    "$RP" --version | sed 's/^/        /'
else
    say "rustc : MISSING"
    SELFFAIL="$SELFFAIL rustc"
fi

if [ -f "$ROOT/src-tauri/resources/libpdfium.so" ]; then
    say "libpdfium.so        : OK"
else
    say "libpdfium.so        : MISSING"
    SELFFAIL="$SELFFAIL libpdfium.so"
fi
if [ -f "$ROOT/src-tauri/resources/pdfium-LICENSE.txt" ]; then
    say "pdfium-LICENSE.txt  : OK"
else
    say "pdfium-LICENSE.txt  : MISSING"
    SELFFAIL="$SELFFAIL pdfium-LICENSE.txt"
fi

# ---------------- BEAT 4: verdict ----------------
beat "4-VERDICT"
WARNS="$(printf '%s\n' $WARNS | sort -u | tr '\n' ' ')"
if [ -n "${WARNS// }" ]; then
    say "WARN items:$WARNS"
fi
SELFFAIL="$(printf '%s\n' $SELFFAIL | sort -u | tr '\n' ' ')"
if [ -n "${SELFFAIL// }" ]; then
    for f in $SELFFAIL; do say "FAIL item:$f"; done
    say "GATE-BOOTSTRAP: FAIL"
    exit 1
fi
say "GATE-BOOTSTRAP: PASS"
exit 0
