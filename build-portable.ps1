#requires -Version 5.1
<#
  组装原生版便携 zip：
    1) 编译独立卸载程序（build-uninstaller.ps1）
    2) 把 build\github-accelerator.exe 复制为「网络加速器.exe」，并与卸载程序、文档、LICENSE 一起压成 zip
  用法：pwsh -File build-portable.ps1 [-Exe <exe 路径>] [-OutZip <zip 路径>]
#>
param(
    [string]$Exe = '',
    [string]$OutZip = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = $PSScriptRoot
if (-not $Exe) { $Exe = Join-Path $root 'build\github-accelerator.exe' }
if (-not $OutZip) { $OutZip = Join-Path $root 'dist\github-accelerator-native-portable-v2.0.0.zip' }
if (-not (Test-Path -LiteralPath $Exe)) { throw "缺少原生可执行文件: $Exe（先运行 build.ps1）" }

$uninstaller = Join-Path $root 'build\tools\卸载程序.exe'
& (Join-Path $root 'build-uninstaller.ps1') -OutFile $uninstaller | Out-Host
if (-not (Test-Path -LiteralPath $uninstaller)) { throw "卸载程序编译产物缺失: $uninstaller" }

$distRoot = Join-Path $root 'dist'
New-Item -ItemType Directory -Path $distRoot -Force | Out-Null
$stage = Join-Path $distRoot ('_stage-' + [guid]::NewGuid().ToString('N').Substring(0, 6))
New-Item -ItemType Directory -Path $stage -Force | Out-Null
try {
    Copy-Item -LiteralPath $Exe -Destination (Join-Path $stage '网络加速器.exe') -Force
    Copy-Item -LiteralPath $uninstaller -Destination (Join-Path $stage '卸载程序.exe') -Force
    foreach ($f in @('README.md', '使用说明.txt', '便携版说明.txt', 'LICENSE')) {
        $src = Join-Path $root $f
        if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $stage $f) -Force }
    }

    $outDir = Split-Path -Parent $OutZip
    if (-not (Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
    if (Test-Path -LiteralPath $OutZip) { Remove-Item -LiteralPath $OutZip -Force }
    [IO.Compression.ZipFile]::CreateFromDirectory($stage, $OutZip, [IO.Compression.CompressionLevel]::Optimal, $false)
} finally {
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
}

$zip = Get-Item -LiteralPath $OutZip
Write-Output ("已生成原生版便携包: {0} ({1:N1} KB)" -f $zip.FullName, ($zip.Length / 1KB))
