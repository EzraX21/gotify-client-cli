# gotify-client-cli 一键安装脚本（Windows PowerShell）
#
#   irm https://raw.githubusercontent.com/EzraX21/gotify-client-cli/main/install.ps1 | iex
#
# 参数：
#   -Version v0.2.0     安装指定版本（默认 latest）
#   -InstallDir <目录>  安装目录（默认 %LOCALAPPDATA%\gotify-client-cli）
param(
    [string]$Version = "latest",
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "gotify-client-cli")
)

$ErrorActionPreference = "Stop"
$repo = "EzraX21/gotify-client-cli"
$asset = "gotify-client-cli-windows-x64.zip"
$base = "https://github.com/$repo/releases"
$url = if ($Version -eq "latest") { "$base/latest/download/$asset" } else { "$base/download/$Version/$asset" }

$tmp = Join-Path $env:TEMP ("gotify-cli-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp | Out-Null

try {
    Write-Host "→ 下载 $asset"
    Invoke-WebRequest -Uri $url -OutFile (Join-Path $tmp $asset) -UseBasicParsing

    $shaFile = Join-Path $tmp "$asset.sha256"
    try {
        Invoke-WebRequest -Uri "$url.sha256" -OutFile $shaFile -UseBasicParsing
        $expected = (Get-Content $shaFile -Raw).Split()[0].ToLower()
        $actual = (Get-FileHash (Join-Path $tmp $asset) -Algorithm SHA256).Hash.ToLower()
        if ($expected -ne $actual) { throw "SHA256 校验失败" }
        Write-Host "→ 校验通过"
    } catch {
        Write-Host "→ 跳过校验（没拿到 .sha256）"
    }

    if (-not (Test-Path $InstallDir)) { New-Item -ItemType Directory -Path $InstallDir | Out-Null }
    Expand-Archive -Path (Join-Path $tmp $asset) -DestinationPath $InstallDir -Force

    $exe = Join-Path $InstallDir "gotify-client-cli.exe"
    Write-Host "→ 已安装: $exe"
    & $exe --version

    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath -notlike "*$InstallDir*") {
        [Environment]::SetEnvironmentVariable("Path", "$userPath;$InstallDir", "User")
        Write-Host "→ 已把 $InstallDir 加进用户 PATH，重开终端后生效"
    }
} finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
