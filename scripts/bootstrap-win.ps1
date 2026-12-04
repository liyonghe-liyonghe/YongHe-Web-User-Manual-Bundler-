# bootstrap-win.ps1 - Windows bootstrap entry for the YongHe web user manual bundler project.
# Plan: U5 (Linux same-source adaptation) / spec XS-6 (env slot + deps declaration + bootstrap) / XS-11 (verdict line).
# Four beats: 1 detect -> 2 auto-install missing -> 3 full self-check -> 4 verdict.
# Verdict line: "GATE-BOOTSTRAP: PASS" (exit 0) | "GATE-BOOTSTRAP: FAIL" (exit 1) | usage error (exit 2).
# Text form: ASCII only / UTF-8 no BOM / LF (repo .gitattributes baseline, U2).

param(
    [switch]$DetectOnly   # run detect + self-check, never auto-install
)

if ($args.Count -gt 0) {
    Write-Host "GATE-BOOTSTRAP: FAIL (usage error: unknown arguments: $($args -join ' '))"
    exit 2
}

$Failures = New-Object System.Collections.Generic.List[string]
$Missing  = New-Object System.Collections.Generic.List[string]

function Write-Beat([string]$Name) {
    Write-Host ""
    Write-Host ("=== BEAT {0} ===" -f $Name)
}

function Resolve-Cmd([string]$Name) {
    $c = Get-Command -Name $Name -ErrorAction SilentlyContinue
    if ($c) { return [string]$c.Source }
    return $null
}

function Test-WebView2Runtime {
    $keys = @(
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
        'HKLM:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
        'HKCU:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
    )
    foreach ($k in $keys) {
        if (Test-Path $k) {
            $p = Get-ItemProperty -Path $k
            if ($p.pv) { return [string]$p.pv }
        }
    }
    return $null
}

$projRoot = Split-Path -Parent $PSScriptRoot

# ---------------- BEAT 1: detect ----------------
Write-Beat "1-DETECT"

$cargo = Resolve-Cmd 'cargo'
if ($cargo) {
    Write-Host ("cargo    : OK   ({0})" -f $cargo)
    (& cargo --version 2>$null) | ForEach-Object { Write-Host ("           {0}" -f $_) }
} else {
    Write-Host "cargo    : MISSING"
    [void]$Missing.Add('rust-toolchain')
}

$rustc = Resolve-Cmd 'rustc'
if ($rustc) {
    Write-Host ("rustc    : OK   ({0})" -f $rustc)
    (& rustc --version 2>$null) | ForEach-Object { Write-Host ("           {0}" -f $_) }
} else {
    Write-Host "rustc    : MISSING"
    [void]$Missing.Add('rust-toolchain')
}

$wv2 = Test-WebView2Runtime
if ($wv2) {
    Write-Host ("webview2 : OK   (pv={0})" -f $wv2)
} else {
    Write-Host "webview2 : MISSING"
    [void]$Missing.Add('webview2-runtime')
}

$pdfiumDll = Join-Path $projRoot 'src-tauri\resources\pdfium.dll'
if (Test-Path $pdfiumDll) {
    Write-Host ("pdfium.dll          : OK   ({0} bytes)" -f (Get-Item $pdfiumDll).Length)
} else {
    Write-Host "pdfium.dll          : MISSING"
    [void]$Failures.Add('bundled:src-tauri/resources/pdfium.dll')
}
$licTxt = Join-Path $projRoot 'src-tauri\resources\pdfium-LICENSE.txt'
if (Test-Path $licTxt) {
    Write-Host "pdfium-LICENSE.txt  : OK"
} else {
    Write-Host "pdfium-LICENSE.txt  : MISSING"
    [void]$Failures.Add('bundled:src-tauri/resources/pdfium-LICENSE.txt')
}

# ---------------- BEAT 2: auto-install missing ----------------
Write-Beat "2-INSTALL"
if ($Missing.Count -eq 0) {
    Write-Host "nothing missing, install beat skipped"
} elseif ($DetectOnly) {
    Write-Host ("detect-only mode: {0} item(s) left uninstalled: {1}" -f $Missing.Count, ($Missing -join ', '))
} else {
    $winget = Resolve-Cmd 'winget'
    if (-not $winget) {
        Write-Host "winget not on PATH: manual install required for: $($Missing -join ', ')"
    } else {
        foreach ($item in $Missing) {
            switch ($item) {
                'rust-toolchain' {
                    Write-Host "installing rust toolchain via winget (Rustlang.Rustup) ..."
                    (& $winget install --id Rustlang.Rustup --accept-source-agreements --accept-package-agreements --silent) | Out-Host
                }
                'webview2-runtime' {
                    Write-Host "installing WebView2 runtime via winget (Microsoft.EdgeWebView2Runtime) ..."
                    (& $winget install --id Microsoft.EdgeWebView2Runtime --accept-source-agreements --accept-package-agreements --silent) | Out-Host
                }
            }
        }
    }
    if ($Missing -contains 'rust-toolchain') {
        $cargoBin = Join-Path $env:USERPROFILE '.cargo\bin'
        if (Test-Path $cargoBin) { $env:Path = $env:Path + ';' + $cargoBin }
    }
}

# ---------------- BEAT 3: full self-check ----------------
Write-Beat "3-SELFCHECK"

$cargo2 = Resolve-Cmd 'cargo'
if ($cargo2) {
    Write-Host ("cargo    : OK   ({0})" -f $cargo2)
    (& cargo --version 2>$null) | ForEach-Object { Write-Host ("           {0}" -f $_) }
} else {
    Write-Host "cargo    : MISSING"
    [void]$Failures.Add('cargo')
}

$rustc2 = Resolve-Cmd 'rustc'
if ($rustc2) {
    Write-Host ("rustc    : OK   ({0})" -f $rustc2)
    (& rustc --version 2>$null) | ForEach-Object { Write-Host ("           {0}" -f $_) }
} else {
    Write-Host "rustc    : MISSING"
    [void]$Failures.Add('rustc')
}

$wv2b = Test-WebView2Runtime
if ($wv2b) {
    Write-Host ("webview2 : OK   (pv={0})" -f $wv2b)
} else {
    Write-Host "webview2 : MISSING"
    [void]$Failures.Add('webview2-runtime')
}

if (-not (Test-Path $pdfiumDll)) { [void]$Failures.Add('bundled:src-tauri/resources/pdfium.dll') }
if (-not (Test-Path $licTxt))   { [void]$Failures.Add('bundled:src-tauri/resources/pdfium-LICENSE.txt') }
Write-Host ("bundled loose files re-checked: pdfium.dll / pdfium-LICENSE.txt")

# ---------------- BEAT 4: verdict ----------------
Write-Beat "4-VERDICT"
$unique = @($Failures | Select-Object -Unique)
if ($unique.Count -gt 0) {
    foreach ($f in $unique) { Write-Host ("FAIL item: {0}" -f $f) }
    Write-Host "GATE-BOOTSTRAP: FAIL"
    exit 1
}
Write-Host "GATE-BOOTSTRAP: PASS"
exit 0
