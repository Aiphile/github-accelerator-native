#requires -Version 5.1
<#
  一键构建原生版完整发布物：
    1) build.ps1 编译 build\github-accelerator.exe
    2) build-portable.ps1 生成 dist\github-accelerator-native-portable-v2.0.0.zip（含 卸载程序.exe）
    3) build-installer.ps1 生成 dist\github-accelerator-native-setup-v2.0.0.exe
    4) 写出 dist\SHA256SUMS.txt
  用法：pwsh -File build-release.ps1 [-MinGW "D:\tools\mingw64\mingw64\bin"]
#>
param(
    [string]$MinGW = 'D:\tools\mingw64\mingw64\bin'
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
& (Join-Path $root 'build.ps1') -MinGW $MinGW | Out-Host
if ($LASTEXITCODE -ne 0) { throw "build.ps1 失败" }

$zip = Join-Path $root 'dist\github-accelerator-native-portable-v2.0.0.zip'
$setup = Join-Path $root 'dist\github-accelerator-native-setup-v2.0.0.exe'
& (Join-Path $root 'build-portable.ps1') -Exe (Join-Path $root 'build\github-accelerator.exe') -OutZip $zip | Out-Host
& (Join-Path $root 'build-installer.ps1') -PayloadZip $zip -OutFile $setup | Out-Host

$lines = foreach ($f in @($zip, $setup, (Join-Path $root 'build\github-accelerator.exe'))) {
    $h = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLowerInvariant()
    "{0}  {1}" -f $h, (Split-Path -Leaf $f)
}
$sumFile = Join-Path $root 'dist\SHA256SUMS.txt'
[IO.File]::WriteAllLines($sumFile, [string[]]$lines, (New-Object System.Text.UTF8Encoding($false)))
Write-Output "已生成 dist\SHA256SUMS.txt"
